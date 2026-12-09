use crate::ast::{
    BinOp, Effect, EpistemicTag, Expr, FieldInit, FnContract, FnItem, Item, MatchArm, Module, Param,
    Pattern, RecordItem, Stmt, Type,
};
use crate::error::{Error, Result};
use crate::lex::{tokenize, Token, TokenKind};

pub fn parse(source: &str) -> Result<Module> {
    // #23: annotate lex/parse errors with 1-based line:col at the single
    // chokepoint, so every surface (JSON envelope, Display, LSP, diagnose)
    // carries the position without plumbing source through each site.
    parse_inner(source).map_err(|e| crate::error::annotate_position(e, source))
}

fn parse_inner(source: &str) -> Result<Module> {
    let tokens = tokenize(source)?;
    let mut p = Parser {
        tokens: &tokens,
        index: 0,
    };
    p.parse_module()
}

struct Parser<'a> {
    tokens: &'a [Token],
    index: usize,
}

impl<'a> Parser<'a> {
    fn current(&self) -> &Token {
        &self.tokens[self.index]
    }

    fn peek(&self, offset: usize) -> &TokenKind {
        let i = self.index + offset;
        if i < self.tokens.len() {
            &self.tokens[i].kind
        } else {
            &TokenKind::Eof
        }
    }

    fn bump(&mut self) -> &Token {
        let t = &self.tokens[self.index];
        if self.index + 1 < self.tokens.len() {
            self.index += 1;
        }
        t
    }

    fn expect(&mut self, kind: TokenKind) -> Result<()> {
        let tok = self.current().clone();
        if std::mem::discriminant(&tok.kind) == std::mem::discriminant(&kind) {
            self.bump();
            Ok(())
        } else {
            Err(Error::Parse {
                offset: tok.offset,
                message: format!("expected {kind:?}, found {:?}", tok.kind),
            })
        }
    }

    fn expect_ident(&mut self) -> Result<String> {
        match &self.current().kind {
            TokenKind::Ident(name) => {
                let name = name.clone();
                self.bump();
                Ok(name)
            }
            other => Err(Error::Parse {
                offset: self.current().offset,
                message: format!("expected identifier, found {other:?}"),
            }),
        }
    }

    /// `foo` or `foo.bar.baz` (for types).
    fn expect_path(&mut self) -> Result<String> {
        let mut name = self.expect_ident()?;
        while matches!(self.current().kind, TokenKind::Dot) {
            self.bump();
            let part = self.expect_ident()?;
            name.push('.');
            name.push_str(&part);
        }
        Ok(name)
    }

    /// Import path — same as [`expect_path`], but do **not** swallow dense pub markers
    /// `.f` / `.r` / `.e` that start the next item (`i foo` then `.f bar()…`).
    fn expect_import_path(&mut self) -> Result<String> {
        let mut name = self.expect_ident()?;
        while matches!(self.current().kind, TokenKind::Dot) {
            let dense_pub = self.peek_soft_item_kw(1, "f", TokenKind::Fn)
                || self.peek_soft_item_kw(1, "r", TokenKind::Record)
                || self.peek_soft_item_kw(1, "e", TokenKind::Enum);
            if dense_pub {
                let name_at = self.soft_item_name_offset(1);
                if matches!(self.peek(name_at), TokenKind::Ident(_)) {
                    break;
                }
            }
            self.bump();
            let part = self.expect_ident()?;
            name.push('.');
            name.push_str(&part);
        }
        Ok(name)
    }

    /// True when `.A.B {` follows (qualified record lit). Not `(` — that is method call.
    fn path_ends_with_record(&self) -> bool {
        let mut i = 0;
        while matches!(self.peek(i), TokenKind::Dot)
            && matches!(self.peek(i + 1), TokenKind::Ident(_))
        {
            i += 2;
        }
        i > 0 && matches!(self.peek(i), TokenKind::LBrace)
    }

    /// #32 — dense-syntax disambiguation: when a capitalized `Ident` is
    /// immediately followed by `{` AND the token before the Ident is a
    /// comparison/logical operator (`cmp Ident {`), the Ident is a variant
    /// reference — the `{` belongs to the enclosing dense-if / ternary /
    /// loop (`?l==Green{…}:{…}`). Record literals in expression position
    /// are written after `=`, `(`, `,`, `[` or at statement start; those
    /// still parse as records. `x == Green{a:1}` needs `(Green{a:1})`.
    fn prev_forbids_record_lit(&self) -> bool {
        self.index >= 2
            && matches!(
                self.tokens[self.index - 2].kind,
                TokenKind::EqEq
                    | TokenKind::BangEq
                    | TokenKind::Lt
                    | TokenKind::Le
                    | TokenKind::Gt
                    | TokenKind::Ge
                    | TokenKind::AmpAmp
            )
    }

    fn bump_soft_item_kw(&mut self, dense: &str, kind: TokenKind) -> Result<()> {
        match &self.current().kind {
            k if std::mem::discriminant(k) == std::mem::discriminant(&kind) => {
                self.bump();
                Ok(())
            }
            TokenKind::Ident(name) if name == dense => {
                self.bump();
                Ok(())
            }
            other => Err(Error::Parse {
                offset: self.current().offset,
                message: format!("expected `{dense}` or {kind:?}, found {other:?}"),
            }),
        }
    }

    /// Compact surface: optional `/` after soft item kw (`m/hello`, `f/main`, `i/app`).
    fn bump_soft_item_glue(&mut self) {
        if matches!(self.current().kind, TokenKind::Slash) {
            self.bump();
        }
    }

    /// After soft kw at `offset`, name ident is at `offset+1` (space) or `offset+2` if `/` glue.
    fn soft_item_name_offset(&self, kw_offset: usize) -> usize {
        if matches!(self.peek(kw_offset + 1), TokenKind::Slash) {
            kw_offset + 2
        } else {
            kw_offset + 1
        }
    }

    fn at_soft_item_kw(&self, dense: &str, kind: TokenKind) -> bool {
        matches!(&self.current().kind, k if std::mem::discriminant(k) == std::mem::discriminant(&kind))
            || matches!(&self.current().kind, TokenKind::Ident(name) if name == dense)
    }

    fn peek_soft_item_kw(&self, offset: usize, dense: &str, kind: TokenKind) -> bool {
        match self.peek(offset) {
            k if std::mem::discriminant(k) == std::mem::discriminant(&kind) => true,
            TokenKind::Ident(name) if name == dense => true,
            _ => false,
        }
    }

    fn parse_module(&mut self) -> Result<Module> {
        self.bump_soft_item_kw("m", TokenKind::Module)?;
        self.bump_soft_item_glue();
        let name = self.expect_ident()?;
        let mut items = Vec::new();
        while !matches!(self.current().kind, TokenKind::Eof) {
            items.push(self.parse_item()?);
        }
        Ok(Module { name, items })
    }

    fn parse_item(&mut self) -> Result<Item> {
        // Dense pub: `.f` / `.r` / `.e`.
        let is_pub = if matches!(self.current().kind, TokenKind::Pub) {
            self.bump();
            true
        } else if matches!(self.current().kind, TokenKind::Dot)
            && (self.peek_soft_item_kw(1, "f", TokenKind::Fn)
                || self.peek_soft_item_kw(1, "r", TokenKind::Record)
                || self.peek_soft_item_kw(1, "e", TokenKind::Enum))
        {
            self.bump();
            true
        } else {
            false
        };
        if self.at_soft_item_kw("i", TokenKind::Import) {
            if is_pub {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "`pub` cannot apply to import".into(),
                });
            }
            self.bump_soft_item_kw("i", TokenKind::Import)?;
            self.bump_soft_item_glue();
            let name = self.expect_import_path()?;
            return Ok(Item::Import { name });
        }
        if self.at_soft_item_kw("r", TokenKind::Record) {
            return Ok(Item::Record(self.parse_record(is_pub)?));
        }
        if self.at_soft_item_kw("e", TokenKind::Enum) {
            return Ok(Item::Enum(self.parse_enum(is_pub)?));
        }
        if self.at_soft_item_kw("f", TokenKind::Fn) {
            return Ok(Item::Fn(self.parse_fn(is_pub)?));
        }
        Err(Error::Parse {
            offset: self.current().offset,
            message: format!("expected item, found {:?}", self.current().kind),
        })
    }

    fn parse_record(&mut self, is_pub: bool) -> Result<RecordItem> {
        self.bump_soft_item_kw("r", TokenKind::Record)?;
        self.bump_soft_item_glue();
        let name = self.expect_ident()?;
        let type_params = self.parse_type_params_opt()?;
        self.expect(TokenKind::LBrace)?;
        let mut fields = Vec::new();
        while !matches!(self.current().kind, TokenKind::RBrace) {
            let fname = self.expect_ident()?;
            self.expect(TokenKind::Colon)?;
            let ty = self.parse_type()?;
            fields.push(Param { name: fname, ty });
            if matches!(self.current().kind, TokenKind::Comma) {
                self.bump();
            }
        }
        self.expect(TokenKind::RBrace)?;
        Ok(RecordItem {
            name,
            type_params,
            fields,
            is_pub,
        })
    }

    fn parse_enum(&mut self, is_pub: bool) -> Result<crate::ast::EnumItem> {
        self.bump_soft_item_kw("e", TokenKind::Enum)?;
        self.bump_soft_item_glue();
        let name = self.expect_ident()?;
        let type_params = self.parse_type_params_opt()?;
        self.expect(TokenKind::LBrace)?;
        let mut variants = Vec::new();
        while !matches!(self.current().kind, TokenKind::RBrace) {
            let vname = self.expect_ident()?;
            let fields = if matches!(self.current().kind, TokenKind::LParen) {
                self.bump();
                let mut tys = Vec::new();
                if !matches!(self.current().kind, TokenKind::RParen) {
                    loop {
                        tys.push(self.parse_type()?);
                        if matches!(self.current().kind, TokenKind::Comma) {
                            self.bump();
                            continue;
                        }
                        break;
                    }
                }
                self.expect(TokenKind::RParen)?;
                tys
            } else {
                Vec::new()
            };
            variants.push(crate::ast::EnumVariant {
                name: vname,
                fields,
            });
            if matches!(self.current().kind, TokenKind::Comma) {
                self.bump();
            }
        }
        self.expect(TokenKind::RBrace)?;
        Ok(crate::ast::EnumItem {
            name,
            type_params,
            variants,
            is_pub,
        })
    }

    fn parse_fn_name(&mut self) -> Result<String> {
        let mut name = self.expect_ident()?;
        while matches!(self.current().kind, TokenKind::Dot) {
            self.bump();
            let part = self.expect_ident()?;
            name.push('.');
            name.push_str(&part);
        }
        Ok(name)
    }

    fn parse_fn(&mut self, is_pub: bool) -> Result<FnItem> {
        self.bump_soft_item_kw("f", TokenKind::Fn)?;
        self.bump_soft_item_glue();
        let name = self.parse_fn_name()?;
        let type_params = self.parse_type_params_opt()?;
        self.expect(TokenKind::LParen)?;
        let mut params = Vec::new();
        if !matches!(self.current().kind, TokenKind::RParen) {
            loop {
                let pname = self.expect_ident()?;
                self.expect(TokenKind::Colon)?;
                let ty = self.parse_type()?;
                params.push(Param { name: pname, ty });
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                    continue;
                }
                break;
            }
        }
        self.expect(TokenKind::RParen)?;
        // Dense `>` or verbose `->`.
        match self.current().kind {
            TokenKind::Arrow | TokenKind::Gt => {
                self.bump();
            }
            _ => {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: format!(
                        "expected `>` or `->`, found {:?}",
                        self.current().kind
                    ),
                });
            }
        }
        let ret = self.parse_type()?;
        let effects = self.parse_effects()?;
        let contract = self.parse_contract()?;
        let (body, body_spans) = self.parse_block_spanned()?;
        Ok(FnItem {
            name,
            type_params,
            params,
            ret,
            effects,
            contract,
            body,
            body_spans,
            is_pub,
        })
    }

    /// F-AG-04 / F-HF-04: `@pre{expr}` `@post{expr}` `@fuel{N}` (order free, each at most once).
    fn parse_contract(&mut self) -> Result<FnContract> {
        let mut contract = FnContract::default();
        while matches!(self.current().kind, TokenKind::At) {
            let at_off = self.current().offset;
            self.bump(); // @
            let tag = self.expect_ident()?;
            match tag.as_str() {
                "pre" => {
                    if contract.pre.is_some() {
                        return Err(Error::Parse {
                            offset: at_off,
                            message: "duplicate `@pre`".into(),
                        });
                    }
                    self.expect(TokenKind::LBrace)?;
                    let expr = self.parse_expr()?;
                    self.expect(TokenKind::RBrace)?;
                    contract.pre = Some(expr);
                }
                "post" => {
                    if contract.post.is_some() {
                        return Err(Error::Parse {
                            offset: at_off,
                            message: "duplicate `@post`".into(),
                        });
                    }
                    self.expect(TokenKind::LBrace)?;
                    let expr = self.parse_expr()?;
                    self.expect(TokenKind::RBrace)?;
                    contract.post = Some(expr);
                }
                "fuel" => {
                    if contract.fuel.is_some() {
                        return Err(Error::Parse {
                            offset: at_off,
                            message: "duplicate `@fuel`".into(),
                        });
                    }
                    self.expect(TokenKind::LBrace)?;
                    let TokenKind::Int(n) = self.current().kind.clone() else {
                        return Err(Error::Parse {
                            offset: self.current().offset,
                            message: "`@fuel` expects Int literal".into(),
                        });
                    };
                    self.bump();
                    self.expect(TokenKind::RBrace)?;
                    if n < 0 {
                        return Err(Error::Parse {
                            offset: at_off,
                            message: "`@fuel` must be >= 0".into(),
                        });
                    }
                    contract.fuel = Some(n);
                }
                other => {
                    return Err(Error::Parse {
                        offset: at_off,
                        message: format!(
                            "unknown contract tag `@{other}` (known: pre, post, fuel)"
                        ),
                    });
                }
            }
        }
        Ok(contract)
    }

    fn parse_type_params_opt(&mut self) -> Result<Vec<String>> {
        if !matches!(self.current().kind, TokenKind::LBracket) {
            return Ok(Vec::new());
        }
        self.bump();
        let mut params = Vec::new();
        if !matches!(self.current().kind, TokenKind::RBracket) {
            loop {
                params.push(self.expect_ident()?);
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                    continue;
                }
                break;
            }
        }
        self.expect(TokenKind::RBracket)?;
        Ok(params)
    }

    fn parse_type_args(&mut self) -> Result<Vec<Type>> {
        self.expect(TokenKind::LBracket)?;
        let mut args = Vec::new();
        if !matches!(self.current().kind, TokenKind::RBracket) {
            loop {
                args.push(self.parse_type()?);
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                    continue;
                }
                break;
            }
        }
        self.expect(TokenKind::RBracket)?;
        Ok(args)
    }

    /// `[…]` followed by `(` or `{` → type application, not index.
    fn type_args_before_call_or_record(&self) -> bool {
        if !matches!(self.peek(0), TokenKind::LBracket) {
            return false;
        }
        let mut depth = 0usize;
        let mut i = 0usize;
        loop {
            match self.peek(i) {
                TokenKind::LBracket => {
                    depth += 1;
                    i += 1;
                }
                TokenKind::RBracket => {
                    if depth == 0 {
                        return false;
                    }
                    depth -= 1;
                    i += 1;
                    if depth == 0 {
                        return matches!(self.peek(i), TokenKind::LParen | TokenKind::LBrace);
                    }
                }
                TokenKind::Eof => return false,
                _ => i += 1,
            }
        }
    }

    fn parse_effects(&mut self) -> Result<Vec<Effect>> {
        // Dense `/io` or verbose `! io`.
        if !matches!(
            self.current().kind,
            TokenKind::Bang | TokenKind::Slash
        ) {
            return Ok(Vec::new());
        }
        self.bump();
        let mut effects = Vec::new();
        loop {
            let name = self.expect_ident()?;
            let Some(eff) = Effect::parse(&name) else {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: format!(
                        "unknown effect `{name}` (known: io, quantum, fs, net, async, tui, rea, stats, ml)"
                    ),
                });
            };
            if !effects.contains(&eff) {
                effects.push(eff);
            }
            if matches!(self.current().kind, TokenKind::Comma) {
                self.bump();
                continue;
            }
            break;
        }
        Ok(effects)
    }

    fn parse_type(&mut self) -> Result<Type> {
        let name = self.expect_path()?;
        // F-ML-01/02: `Ten[T]` or `Ten[T;2,3]` (static shape after `;`).
        if name == "Tensor" || name == "Ten" {
            return self.parse_tensor_type();
        }
        let args = if matches!(self.current().kind, TokenKind::LBracket) {
            self.parse_type_args()?
        } else {
            Vec::new()
        };
        if name == "List" || name == "L" {
            if args.len() != 1 {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "List needs one type argument: L[T] / List[T]".into(),
                });
            }
            return Ok(Type::List {
                elem: Box::new(args.into_iter().next().unwrap()),
            });
        }
        if name == "Mem" {
            if args.len() != 1 {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "Mem needs one type argument: Mem[T]".into(),
                });
            }
            return Ok(Type::Mem {
                elem: Box::new(args.into_iter().next().unwrap()),
            });
        }
        if name == "Task" {
            if args.len() != 1 {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "Task needs one type argument: Task[T]".into(),
                });
            }
            return Ok(Type::Task {
                elem: Box::new(args.into_iter().next().unwrap()),
            });
        }
        if name == "Map" || name == "M" {
            if args.len() != 2 {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "Map needs two type arguments: M[K, V] / Map[K, V]".into(),
                });
            }
            let mut it = args.into_iter();
            return Ok(Type::Map {
                key: Box::new(it.next().unwrap()),
                val: Box::new(it.next().unwrap()),
            });
        }
        if name == "Chan" {
            if args.len() != 1 {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "Chan needs one type argument: Chan[T]".into(),
                });
            }
            return Ok(Type::Chan {
                elem: Box::new(args.into_iter().next().unwrap()),
            });
        }
        // F-HF-01 — Verified[T] / V[T], Inferred[T] / Inf[T] / Assumed[T], Tainted[T] / Tn[T].
        // Bare `V` (no args) stays a type variable.
        let epi = match name.as_str() {
            "Verified" => Some(EpistemicTag::Verified),
            "V" if !args.is_empty() => Some(EpistemicTag::Verified),
            "Inferred" | "Inf" | "Assumed" => Some(EpistemicTag::Inferred),
            "Tainted" | "Tn" => Some(EpistemicTag::Tainted),
            _ => None,
        };
        if let Some(tag) = epi {
            if args.len() != 1 {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: format!("{name} needs one type argument: {name}[T]"),
                });
            }
            return Ok(Type::Epistemic {
                tag,
                elem: Box::new(args.into_iter().next().unwrap()),
            });
        }
        // `Fn[params…, ret]` — last arg is return type (see ast::Type::Fn).
        if name == "Fn" {
            if args.is_empty() {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "Fn needs return type: Fn[Ret] or Fn[P0, P1, Ret]".into(),
                });
            }
            let mut args = args;
            let ret = args.pop().unwrap();
            return Ok(Type::Fn {
                params: args,
                ret: Box::new(ret),
            });
        }
        Ok(match name.as_str() {
            // Dense single-letter builtins reserved (not type vars).
            "U" | "Unit" if args.is_empty() => Type::Unit,
            "S" | "Str" if args.is_empty() => Type::Str,
            "I" | "Int" if args.is_empty() => Type::Int,
            "F" | "Float" | "F64" | "Fp64" if args.is_empty() => Type::Float,
            "F32" | "Fp32" if args.is_empty() => Type::Fp32,
            "F16" | "Fp16" if args.is_empty() => Type::Fp16,
            "BF16" | "Bf16" if args.is_empty() => Type::Bf16,
            "I8" | "Int8" if args.is_empty() => Type::Int8,
            "I4" | "Int4" if args.is_empty() => Type::Int4,
            "B" | "Bool" if args.is_empty() => Type::Bool,
            "Q" | "Qubit" if args.is_empty() => Type::Qubit,
            _ if args.is_empty()
                && name.len() == 1
                && name.chars().next().is_some_and(|c| c.is_ascii_uppercase()) =>
            {
                // Remaining single uppercase → type variable (T, A, X, …)
                Type::Var { name }
            }
            _ => Type::Named { name, args },
        })
    }

    fn parse_tensor_type(&mut self) -> Result<Type> {
        self.expect(TokenKind::LBracket)?;
        let elem = self.parse_type()?;
        let shape = if matches!(self.current().kind, TokenKind::Semicolon) {
            self.bump();
            let mut dims = Vec::new();
            loop {
                let TokenKind::Int(n) = self.current().kind.clone() else {
                    return Err(Error::Parse {
                        offset: self.current().offset,
                        message: "tensor shape dims must be Int literals: Ten[T;2,3]".into(),
                    });
                };
                if n < 0 {
                    return Err(Error::Parse {
                        offset: self.current().offset,
                        message: "tensor shape dims must be >= 0".into(),
                    });
                }
                self.bump();
                dims.push(n);
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                    continue;
                }
                break;
            }
            if dims.is_empty() {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: "tensor static shape needs ≥1 dim after `;`".into(),
                });
            }
            Some(dims)
        } else {
            None
        };
        self.expect(TokenKind::RBracket)?;
        Ok(Type::Tensor { elem: Box::new(elem), shape })
    }

    fn parse_block(&mut self) -> Result<Vec<Stmt>> {
        Ok(self.parse_block_spanned()?.0)
    }

    fn parse_block_spanned(&mut self) -> Result<(Vec<Stmt>, Vec<usize>)> {
        self.expect(TokenKind::LBrace)?;
        let mut body = Vec::new();
        let mut spans = Vec::new();
        while !matches!(self.current().kind, TokenKind::RBrace) {
            spans.push(self.current().offset);
            body.push(self.parse_stmt()?);
        }
        self.expect(TokenKind::RBrace)?;
        Ok((body, spans))
    }

    fn parse_stmt(&mut self) -> Result<Stmt> {
        match self.current().kind {
            TokenKind::Let => {
                self.bump();
                let name = self.expect_ident()?;
                self.expect(TokenKind::Eq)?;
                let value = self.parse_expr()?;
                Ok(Stmt::Let { name, value })
            }
            // Dense bind: `n:=0`
            TokenKind::Ident(_) if matches!(self.peek(1), TokenKind::ColonEq) => {
                let name = self.expect_ident()?;
                self.expect(TokenKind::ColonEq)?;
                let value = self.parse_expr()?;
                Ok(Stmt::Let { name, value })
            }
            TokenKind::If | TokenKind::Question => self.parse_if(),
            TokenKind::While | TokenKind::At => {
                self.bump();
                let cond = self.parse_expr()?;
                let body = self.parse_block()?;
                Ok(Stmt::While { cond, body })
            }
            TokenKind::For => {
                self.bump();
                let name = self.expect_ident()?;
                self.expect(TokenKind::In)?;
                let iter = self.parse_expr()?;
                let body = self.parse_block()?;
                Ok(Stmt::For { name, iter, body })
            }
            // Dense for: `%n~xs{…}`
            TokenKind::Percent => {
                self.bump();
                let name = self.expect_ident()?;
                self.expect(TokenKind::Tilde)?;
                let iter = self.parse_expr()?;
                let body = self.parse_block()?;
                Ok(Stmt::For { name, iter, body })
            }
            TokenKind::Match | TokenKind::Hash => self.parse_match(),
            TokenKind::Caret => {
                self.bump();
                // `^#p{...}` / `^match ...` (#24): a dense match right after
                // `^` is the returned value — wrap it as the else-arm of an
                // `if false` so the tail-value propagation of Stmt::If +
                // eval_block's last-value rule applies verbatim.
                if matches!(self.current().kind, TokenKind::Match | TokenKind::Hash) {
                    let m = self.parse_match()?;
                    return Ok(Stmt::If {
                        cond: Expr::Bool { value: false },
                        then_body: Vec::new(),
                        else_body: vec![m],
                    });
                }
                let value = self.parse_expr()?;
                Ok(Stmt::Return { value })
            }
            TokenKind::Ident(ref id) if id == "return" => {
                self.bump();
                let value = self.parse_expr()?;
                Ok(Stmt::Return { value })
            }
            TokenKind::Ident(_) if matches!(self.peek(1), TokenKind::Eq) => {
                let name = self.expect_ident()?;
                self.expect(TokenKind::Eq)?;
                let value = self.parse_expr()?;
                Ok(Stmt::Assign { name, value })
            }
            _ => Ok(Stmt::Expr {
                expr: self.parse_expr()?,
            }),
        }
    }

    fn parse_match(&mut self) -> Result<Stmt> {
        match self.current().kind {
            TokenKind::Match | TokenKind::Hash => {
                self.bump();
            }
            _ => {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: format!("expected match or `#`, found {:?}", self.current().kind),
                });
            }
        }
        let scrutinee = self.parse_expr()?;
        self.expect(TokenKind::LBrace)?;
        let mut arms = Vec::new();
        while !matches!(self.current().kind, TokenKind::RBrace) {
            let pattern = self.parse_pattern()?;
            // Dense `>` or verbose `=>`.
            match self.current().kind {
                TokenKind::FatArrow | TokenKind::Gt => {
                    self.bump();
                }
                _ => {
                    return Err(Error::Parse {
                        offset: self.current().offset,
                        message: format!(
                            "expected `>` or `=>`, found {:?}",
                            self.current().kind
                        ),
                    });
                }
            }
            let body = if matches!(self.current().kind, TokenKind::LBrace) {
                self.parse_block()?
            } else {
                // Dense expr arm: `0>"Explorer"`
                vec![Stmt::Expr {
                    expr: self.parse_expr()?,
                }]
            };
            arms.push(MatchArm { pattern, body });
        }
        self.expect(TokenKind::RBrace)?;
        Ok(Stmt::Match { scrutinee, arms })
    }

    fn parse_pattern(&mut self) -> Result<Pattern> {
        let tok = self.current().clone();
        match tok.kind {
            TokenKind::Int(value) => {
                self.bump();
                Ok(Pattern::Int { value })
            }
            TokenKind::True => {
                self.bump();
                Ok(Pattern::Bool { value: true })
            }
            TokenKind::False => {
                self.bump();
                Ok(Pattern::Bool { value: false })
            }
            TokenKind::Str(value) => {
                self.bump();
                Ok(Pattern::Str { value })
            }
            TokenKind::Ident(name) if name == "_" => {
                self.bump();
                Ok(Pattern::Wild)
            }
            TokenKind::Ident(name) => {
                self.bump();
                let capitalized = name
                    .chars()
                    .next()
                    .map(|c| c.is_ascii_uppercase())
                    .unwrap_or(false);
                if capitalized && matches!(self.current().kind, TokenKind::LParen) {
                    self.bump();
                    let mut args = Vec::new();
                    if !matches!(self.current().kind, TokenKind::RParen) {
                        loop {
                            args.push(self.parse_pattern()?);
                            if matches!(self.current().kind, TokenKind::Comma) {
                                self.bump();
                                continue;
                            }
                            break;
                        }
                    }
                    self.expect(TokenKind::RParen)?;
                    Ok(Pattern::Ctor { name, args })
                } else if capitalized && matches!(self.current().kind, TokenKind::LBrace) {
                    self.bump();
                    let mut fields = Vec::new();
                    while !matches!(self.current().kind, TokenKind::RBrace) {
                        let fname = self.expect_ident()?;
                        self.expect(TokenKind::Colon)?;
                        let pattern = self.parse_pattern()?;
                        fields.push(crate::ast::FieldPattern {
                            name: fname,
                            pattern,
                        });
                        if matches!(self.current().kind, TokenKind::Comma) {
                            self.bump();
                        }
                    }
                    self.expect(TokenKind::RBrace)?;
                    Ok(Pattern::Record { name, fields })
                } else if capitalized {
                    Ok(Pattern::Ctor {
                        name,
                        args: Vec::new(),
                    })
                } else {
                    Ok(Pattern::Bind { name })
                }
            }
            other => Err(Error::Parse {
                offset: tok.offset,
                message: format!("expected pattern, found {other:?}"),
            }),
        }
    }

    /// True when current `?` begins dense if `?cond{…}` (not postfix Try).
    fn looks_like_dense_if(&self) -> bool {
        if !matches!(self.current().kind, TokenKind::Question) {
            return false;
        }
        let mut p = Parser {
            tokens: self.tokens,
            index: self.index + 1,
        };
        match p.parse_expr() {
            Ok(_) => matches!(p.current().kind, TokenKind::LBrace),
            Err(_) => false,
        }
    }

    fn parse_if(&mut self) -> Result<Stmt> {
        match self.current().kind {
            TokenKind::If | TokenKind::Question => {
                self.bump();
            }
            _ => {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: format!("expected if or `?`, found {:?}", self.current().kind),
                });
            }
        }
        let cond = self.parse_expr()?;
        let then_body = self.parse_block()?;
        // Dense else: `:` before `{`; verbose `else`.
        let else_body = if matches!(self.current().kind, TokenKind::Else) {
            self.bump();
            self.parse_block()?
        } else if matches!(self.current().kind, TokenKind::Colon)
            && matches!(self.peek(1), TokenKind::LBrace)
        {
            self.bump();
            self.parse_block()?
        } else {
            Vec::new()
        };
        Ok(Stmt::If {
            cond,
            then_body,
            else_body,
        })
    }

    fn parse_expr(&mut self) -> Result<Expr> {
        // `?cond{a}:{b}` in expression position is a ternary (#407).
        if self.looks_like_dense_if() {
            return self.parse_ternary();
        }
        self.parse_and()
    }

    /// Ternary conditional expression `?cond{a}:{b}` (#407). Arms are single
    /// expressions; statement-position dense-if (`?c{ stmts }:{ stmts }`) is
    /// still parsed by `parse_stmt`/`parse_if` before expressions are tried.
    fn parse_ternary(&mut self) -> Result<Expr> {
        self.bump(); // `?`
        let cond = self.parse_expr()?;
        self.expect(TokenKind::LBrace)?;
        let then = self.parse_expr()?;
        self.expect(TokenKind::RBrace)?;
        self.expect(TokenKind::Colon)?;
        self.expect(TokenKind::LBrace)?;
        let else_ = self.parse_expr()?;
        self.expect(TokenKind::RBrace)?;
        Ok(Expr::If {
            cond: Box::new(cond),
            then: Box::new(then),
            else_: Box::new(else_),
        })
    }

    /// `&&` level (#25) — lower precedence than `==`; short-circuit in eval.
    fn parse_and(&mut self) -> Result<Expr> {
        let mut left = self.parse_equality()?;
        loop {
            if !matches!(self.current().kind, TokenKind::AmpAmp) {
                break;
            }
            self.bump();
            let right = self.parse_equality()?;
            left = Expr::Binary {
                op: BinOp::And,
                left: Box::new(left),
                right: Box::new(right),
            };
        }
        Ok(left)
    }

    fn parse_equality(&mut self) -> Result<Expr> {
        let mut left = self.parse_comparison()?;
        loop {
            let op = match self.current().kind {
                TokenKind::EqEq => BinOp::Eq,
                TokenKind::BangEq => BinOp::Ne,
                _ => break,
            };
            self.bump();
            let right = self.parse_comparison()?;
            left = Expr::Binary {
                op,
                left: Box::new(left),
                right: Box::new(right),
            };
        }
        Ok(left)
    }

    fn parse_comparison(&mut self) -> Result<Expr> {
        let mut left = self.parse_term()?;
        loop {
            let op = match self.current().kind {
                TokenKind::Lt => BinOp::Lt,
                TokenKind::Le => BinOp::Le,
                TokenKind::Gt => BinOp::Gt,
                TokenKind::Ge => BinOp::Ge,
                _ => break,
            };
            self.bump();
            let right = self.parse_term()?;
            left = Expr::Binary {
                op,
                left: Box::new(left),
                right: Box::new(right),
            };
        }
        Ok(left)
    }

    fn parse_term(&mut self) -> Result<Expr> {
        let mut left = self.parse_factor()?;
        loop {
            let op = match self.current().kind {
                TokenKind::Plus => BinOp::Add,
                TokenKind::Minus => BinOp::Sub,
                _ => break,
            };
            self.bump();
            let right = self.parse_factor()?;
            left = Expr::Binary {
                op,
                left: Box::new(left),
                right: Box::new(right),
            };
        }
        Ok(left)
    }

    fn parse_factor(&mut self) -> Result<Expr> {
        let mut left = self.parse_unary()?;
        loop {
            let op = match self.current().kind {
                TokenKind::Star => BinOp::Mul,
                TokenKind::Slash => BinOp::Div,
                // #25 disambiguation: `%n~xs{…}` starts a dense for
                // statement — never swallow it as modulo when an expression
                // just ended (dense syntax has no statement separators).
                TokenKind::Percent if !self.dense_for_ahead() => BinOp::Rem,
                _ => break,
            };
            self.bump();
            let right = self.parse_unary()?;
            left = Expr::Binary {
                op,
                left: Box::new(left),
                right: Box::new(right),
            };
        }
        Ok(left)
    }

    /// True when the current `Percent` token begins a dense for
    /// (`%name~iter{…}`) instead of a modulo operator (#25).
    fn dense_for_ahead(&self) -> bool {
        matches!(self.peek(1), TokenKind::Ident(_)) && matches!(self.peek(2), TokenKind::Tilde)
    }

    fn parse_unary(&mut self) -> Result<Expr> {
        // Dense `~expr` or verbose `await expr`.
        if matches!(
            self.current().kind,
            TokenKind::Await | TokenKind::Tilde
        ) {
            self.bump();
            let inner = self.parse_unary()?;
            return Ok(Expr::Await {
                inner: Box::new(inner),
            });
        }
        if matches!(self.current().kind, TokenKind::Ident(ref s) if s == "spawn") {
            self.bump();
            return self.parse_spawn_or_call(true);
        }
        // Unary minus (#26): desugar `-x` to `0 - x` so the AST stays a
        // plain binary expression — no backend (eval/VM/AOT/native/fmt)
        // changes. Binds tighter than `*` `/` (this level is below
        // parse_factor in the precedence chain).
        if self.current().kind == TokenKind::Minus {
            self.bump();
            let inner = self.parse_unary()?;
            return Ok(Expr::Binary {
                op: BinOp::Sub,
                left: Box::new(Expr::Int { value: 0 }),
                right: Box::new(inner),
            });
        }
        self.parse_postfix()
    }

    fn parse_postfix(&mut self) -> Result<Expr> {
        let mut expr = self.parse_primary()?;
        loop {
            match self.current().kind {
                TokenKind::Dot => {
                    self.bump();
                    let field = self.expect_ident()?;
                    if matches!(self.current().kind, TokenKind::LParen) {
                        self.bump();
                        let args = self.parse_arg_list()?;
                        self.expect(TokenKind::RParen)?;
                        expr = Expr::MethodCall {
                            object: Box::new(expr),
                            method: field,
                            args,
                        };
                    } else {
                        expr = Expr::Field {
                            object: Box::new(expr),
                            field,
                        };
                    }
                }
                TokenKind::LBracket => {
                    self.bump();
                    let index = self.parse_expr()?;
                    self.expect(TokenKind::RBracket)?;
                    expr = Expr::Index {
                        base: Box::new(expr),
                        index: Box::new(index),
                    };
                }
                TokenKind::LParen => {
                    // Only for non-name calls as CallValue; bare `name(` handled in primary/spawn.
                    // If expr is Name, rewrite as Call for builtins/fns; CallValue also works.
                    self.bump();
                    let args = self.parse_arg_list()?;
                    self.expect(TokenKind::RParen)?;
                    expr = match expr {
                        Expr::Name { name } => Expr::Call {
                            callee: name,
                            type_args: Vec::new(),
                            args,
                        },
                        other => Expr::CallValue {
                            callee: Box::new(other),
                            args,
                        },
                    };
                }
                TokenKind::Question => {
                    // Ambiguity: postfix Try `x?` vs dense if stmt `?cond{…}` after a let/expr.
                    // If `?` starts `?cond{`, leave it for `parse_stmt` / `parse_if`.
                    if self.looks_like_dense_if() {
                        break;
                    }
                    self.bump();
                    expr = Expr::Try {
                        inner: Box::new(expr),
                    };
                }
                _ => break,
            }
        }
        // `([]: List[Int])` / `(1.25: Float)` — after postfix chain.
        if matches!(self.current().kind, TokenKind::Colon) {
            self.bump();
            let ty = self.parse_type()?;
            expr = Expr::Ascribe {
                expr: Box::new(expr),
                ty,
            };
        }
        Ok(expr)
    }

    fn parse_arg_list(&mut self) -> Result<Vec<Expr>> {
        let mut args = Vec::new();
        if !matches!(self.current().kind, TokenKind::RParen) {
            loop {
                args.push(self.parse_expr()?);
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                    continue;
                }
                break;
            }
        }
        Ok(args)
    }

    fn parse_closure(&mut self) -> Result<Expr> {
        self.expect(TokenKind::Pipe)?;
        let mut params = Vec::new();
        if !matches!(self.current().kind, TokenKind::Pipe) {
            loop {
                params.push(self.expect_ident()?);
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                    continue;
                }
                break;
            }
        }
        self.expect(TokenKind::Pipe)?;
        let body = if matches!(self.current().kind, TokenKind::LBrace) {
            // Block: last expr stmt becomes value; wrap as synthetic.
            let stmts = self.parse_block()?;
            block_as_expr(stmts)?
        } else {
            self.parse_expr()?
        };
        Ok(Expr::Closure {
            params,
            body: Box::new(body),
        })
    }

    /// `foo`, `foo()`, `foo[T]()`, `Point { … }`, or same forms after `spawn`.
    /// Qualified calls like `math.add()` parse as `Name` + postfix method and resolve as module fn.
    fn parse_spawn_or_call(&mut self, as_spawn: bool) -> Result<Expr> {
        let mut name = self.expect_ident()?;
        if self.path_ends_with_record() {
            while matches!(self.current().kind, TokenKind::Dot) {
                self.bump();
                let part = self.expect_ident()?;
                name.push('.');
                name.push_str(&part);
            }
        }
        let type_args = if self.type_args_before_call_or_record() {
            self.parse_type_args()?
        } else {
            Vec::new()
        };
        if matches!(self.current().kind, TokenKind::LParen) {
            self.bump();
            let mut args = Vec::new();
            if !matches!(self.current().kind, TokenKind::RParen) {
                loop {
                    args.push(self.parse_expr()?);
                    if matches!(self.current().kind, TokenKind::Comma) {
                        self.bump();
                        continue;
                    }
                    break;
                }
            }
            self.expect(TokenKind::RParen)?;
            if as_spawn {
                Ok(Expr::Spawn {
                    callee: name,
                    type_args,
                    args,
                })
            } else {
                Ok(Expr::Call {
                    callee: name,
                    type_args,
                    args,
                })
            }
        } else if as_spawn {
            Err(Error::Parse {
                offset: self.current().offset,
                message: "spawn expects a call: `spawn foo()`".into(),
            })
        } else if matches!(self.current().kind, TokenKind::LBrace)
            && name
                .chars()
                .next()
                .map(|c| c.is_ascii_uppercase())
                .unwrap_or(false)
            && !self.prev_forbids_record_lit()
        {
            self.bump();
            let mut fields = Vec::new();
            while !matches!(self.current().kind, TokenKind::RBrace) {
                let fname = self.expect_ident()?;
                self.expect(TokenKind::Colon)?;
                let value = self.parse_expr()?;
                fields.push(FieldInit {
                    name: fname,
                    value,
                });
                if matches!(self.current().kind, TokenKind::Comma) {
                    self.bump();
                }
            }
            self.expect(TokenKind::RBrace)?;
            Ok(Expr::RecordLit {
                name,
                type_args,
                fields,
            })
        } else {
            Ok(Expr::Name { name })
        }
    }

    fn parse_primary(&mut self) -> Result<Expr> {
        let tok = self.current().clone();
        match tok.kind {
            TokenKind::Str(value) => {
                self.bump();
                Ok(Expr::Str { value })
            }
            TokenKind::Int(value) => {
                self.bump();
                Ok(Expr::Int { value })
            }
            TokenKind::Float(bits) => {
                self.bump();
                Ok(Expr::Float { bits })
            }
            TokenKind::True => {
                self.bump();
                Ok(Expr::Bool { value: true })
            }
            TokenKind::False => {
                self.bump();
                Ok(Expr::Bool { value: false })
            }
            TokenKind::LBracket => {
                self.bump();
                let mut elems = Vec::new();
                if !matches!(self.current().kind, TokenKind::RBracket) {
                    loop {
                        elems.push(self.parse_expr()?);
                        if matches!(self.current().kind, TokenKind::Comma) {
                            self.bump();
                            continue;
                        }
                        break;
                    }
                }
                self.expect(TokenKind::RBracket)?;
                Ok(Expr::List { elems })
            }
            TokenKind::LParen => {
                self.bump();
                let expr = self.parse_expr()?;
                self.expect(TokenKind::RParen)?;
                Ok(expr)
            }
            TokenKind::Pipe => self.parse_closure(),
            TokenKind::At => self.parse_mem_lit(),
            TokenKind::Ident(_) => self.parse_spawn_or_call(false),
            other => Err(Error::Parse {
                offset: tok.offset,
                message: format!("expected expression, found {other:?}"),
            }),
        }
    }

    /// F-NS-01 — `@mem:hexhash` (expression form; stmt `@` remains dense while).
    fn parse_mem_lit(&mut self) -> Result<Expr> {
        self.expect(TokenKind::At)?;
        let tag = self.expect_ident()?;
        if tag != "mem" {
            return Err(Error::Parse {
                offset: self.current().offset,
                message: format!(
                    "unknown `@{tag}` in expression (use `@mem:hash` for memory refs)"
                ),
            });
        }
        self.expect(TokenKind::Colon)?;
        let hash = match &self.current().kind {
            TokenKind::Ident(s) => {
                let s = s.clone();
                self.bump();
                s
            }
            TokenKind::Str(s) => {
                let s = s.clone();
                self.bump();
                s
            }
            other => {
                return Err(Error::Parse {
                    offset: self.current().offset,
                    message: format!("`@mem:` expects hash ident/str, found {other:?}"),
                });
            }
        };
        if hash.is_empty() {
            return Err(Error::Parse {
                offset: self.current().offset,
                message: "`@mem:` hash must be non-empty".into(),
            });
        }
        Ok(Expr::MemLit { hash })
    }
}

/// Turn a block into a single expression (lets + final expr).
fn block_as_expr(stmts: Vec<Stmt>) -> Result<Expr> {
    if stmts.is_empty() {
        return Err(Error::Parse {
            offset: 0,
            message: "closure block cannot be empty".into(),
        });
    }
    // Prefer last expression statement; otherwise nest as unsupported → take last Expr only.
    if let Some(Stmt::Expr { expr }) = stmts.last() {
        if stmts.len() == 1 {
            return Ok(expr.clone());
        }
        // Multi-stmt body: only allow all-lets + final expr for Wave 1.
        // Represent as nested lets via illegal Name — use Call to a synthetic form:
        // Keep as Closure body requiring single expr: error if not.
        let mut lets = Vec::new();
        for s in &stmts[..stmts.len() - 1] {
            match s {
                Stmt::Let { name, value } => lets.push((name.clone(), value.clone())),
                _ => {
                    return Err(Error::Parse {
                        offset: 0,
                        message: "closure block may only contain `let`s and a final expression"
                            .into(),
                    });
                }
            }
        }
        let mut expr = expr.clone();
        for (name, value) in lets.into_iter().rev() {
            // Desugar let-in as: (|name| expr)(value)
            expr = Expr::CallValue {
                callee: Box::new(Expr::Closure {
                    params: vec![name],
                    body: Box::new(expr),
                }),
                args: vec![value],
            };
        }
        return Ok(expr);
    }
    Err(Error::Parse {
        offset: 0,
        message: "closure block must end with an expression".into(),
    })
}
