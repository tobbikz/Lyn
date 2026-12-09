use crate::error::{Error, Result};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Token {
    pub kind: TokenKind,
    pub offset: usize,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum TokenKind {
    Ident(String),
    Str(String),
    Int(i64),
    /// IEEE-754 bits (`f64::to_bits`) so TokenKind stays `Eq`.
    Float(u64),
    Module,
    Fn,
    Let,
    If,
    Else,
    While,
    For,
    In,
    Record,
    Enum,
    Pub,
    Import,
    Match,
    Await,
    Arrow,
    FatArrow,
    /// Dense bind `:=`.
    ColonEq,
    LParen,
    RParen,
    LBrace,
    RBrace,
    LBracket,
    RBracket,
    Dot,
    Comma,
    Pipe,
    Question,
    /// Dense while `@`.
    At,
    /// Dense match `#`.
    Hash,
    /// Dense return `^`.
    Caret,
    /// Dense await / for-in `~`.
    Tilde,
    /// Dense for `%`.
    Percent,
    /// Logical and `&&` (#25) — short-circuit.
    AmpAmp,
    Eq,
    EqEq,
    Bang,
    BangEq,
    Lt,
    Le,
    Gt,
    Ge,
    Plus,
    Minus,
    Star,
    Slash,
    Colon,
    /// F-ML-02 tensor static shape: `Ten[I;2,3]`.
    Semicolon,
    True,
    False,
    Eof,
}

pub fn tokenize(source: &str) -> Result<Vec<Token>> {
    let mut tokens = Vec::new();
    let bytes = source.as_bytes();
    let mut i = 0;

    while i < bytes.len() {
        let offset = i;
        let c = bytes[i] as char;

        if c.is_whitespace() {
            i += 1;
            continue;
        }

        if c == '/' && i + 1 < bytes.len() && bytes[i + 1] as char == '/' {
            i += 2;
            while i < bytes.len() && bytes[i] as char != '\n' {
                i += 1;
            }
            continue;
        }

        let kind = match c {
            '(' => {
                i += 1;
                TokenKind::LParen
            }
            ')' => {
                i += 1;
                TokenKind::RParen
            }
            '{' => {
                i += 1;
                TokenKind::LBrace
            }
            '}' => {
                i += 1;
                TokenKind::RBrace
            }
            '[' => {
                i += 1;
                TokenKind::LBracket
            }
            ']' => {
                i += 1;
                TokenKind::RBracket
            }
            '.' => {
                i += 1;
                TokenKind::Dot
            }
            ',' => {
                i += 1;
                TokenKind::Comma
            }
            '|' => {
                i += 1;
                TokenKind::Pipe
            }
            '?' => {
                i += 1;
                TokenKind::Question
            }
            ':' if i + 1 < bytes.len() && bytes[i + 1] as char == '=' => {
                i += 2;
                TokenKind::ColonEq
            }
            ':' => {
                i += 1;
                TokenKind::Colon
            }
            ';' => {
                i += 1;
                TokenKind::Semicolon
            }
            '@' => {
                i += 1;
                TokenKind::At
            }
            '#' => {
                i += 1;
                TokenKind::Hash
            }
            '^' => {
                i += 1;
                TokenKind::Caret
            }
            '~' => {
                i += 1;
                TokenKind::Tilde
            }
            '%' => {
                i += 1;
                TokenKind::Percent
            }
            '&' if i + 1 < bytes.len() && bytes[i + 1] as char == '&' => {
                i += 2;
                TokenKind::AmpAmp
            }
            '+' => {
                i += 1;
                TokenKind::Plus
            }
            '*' => {
                i += 1;
                TokenKind::Star
            }
            '/' => {
                i += 1;
                TokenKind::Slash
            }
            '-' if i + 1 < bytes.len() && bytes[i + 1] as char == '>' => {
                i += 2;
                TokenKind::Arrow
            }
            '-' => {
                i += 1;
                TokenKind::Minus
            }
            '=' if i + 1 < bytes.len() && bytes[i + 1] as char == '>' => {
                i += 2;
                TokenKind::FatArrow
            }
            '=' if i + 1 < bytes.len() && bytes[i + 1] as char == '=' => {
                i += 2;
                TokenKind::EqEq
            }
            '=' => {
                i += 1;
                TokenKind::Eq
            }
            '!' if i + 1 < bytes.len() && bytes[i + 1] as char == '=' => {
                i += 2;
                TokenKind::BangEq
            }
            '!' => {
                i += 1;
                TokenKind::Bang
            }
            '<' if i + 1 < bytes.len() && bytes[i + 1] as char == '=' => {
                i += 2;
                TokenKind::Le
            }
            '<' => {
                i += 1;
                TokenKind::Lt
            }
            '>' if i + 1 < bytes.len() && bytes[i + 1] as char == '=' => {
                i += 2;
                TokenKind::Ge
            }
            '>' => {
                i += 1;
                TokenKind::Gt
            }
            '"' => {
                i += 1;
                let start = i;
                while i < bytes.len() && bytes[i] as char != '"' {
                    if bytes[i] as char == '\\' {
                        i += 2;
                    } else {
                        i += 1;
                    }
                }
                if i >= bytes.len() {
                    return Err(Error::Lex {
                        offset,
                        message: "unterminated string".into(),
                    });
                }
                let raw = &source[start..i];
                i += 1;
                TokenKind::Str(unescape(raw))
            }
            c if c.is_ascii_digit() => {
                let start = i;
                i += 1;
                while i < bytes.len() && (bytes[i] as char).is_ascii_digit() {
                    i += 1;
                }
                // Float: require digit after `.` so `xs[0]` / `1.` stay ints / errors cleanly.
                if i + 1 < bytes.len()
                    && bytes[i] == b'.'
                    && (bytes[i + 1] as char).is_ascii_digit()
                {
                    i += 1;
                    while i < bytes.len() && (bytes[i] as char).is_ascii_digit() {
                        i += 1;
                    }
                    let f: f64 = source[start..i].parse().map_err(|_| Error::Lex {
                        offset,
                        message: "invalid float".into(),
                    })?;
                    TokenKind::Float(f.to_bits())
                } else {
                    let n: i64 = source[start..i].parse().map_err(|_| Error::Lex {
                        offset,
                        message: "invalid integer".into(),
                    })?;
                    TokenKind::Int(n)
                }
            }
            c if is_ident_start(c) => {
                let start = i;
                i += 1;
                while i < bytes.len() && is_ident_continue(bytes[i] as char) {
                    i += 1;
                }
                let word = &source[start..i];
                keyword_or_ident(word)
            }
            _ => {
                return Err(Error::Lex {
                    offset,
                    message: format!("unexpected character {c:?}"),
                });
            }
        };

        tokens.push(Token { kind, offset });
    }

    tokens.push(Token {
        kind: TokenKind::Eof,
        offset: source.len(),
    });
    Ok(tokens)
}

fn is_ident_start(c: char) -> bool {
    c.is_ascii_alphabetic() || c == '_'
}

fn is_ident_continue(c: char) -> bool {
    c.is_ascii_alphanumeric() || c == '_'
}

fn keyword_or_ident(word: &str) -> TokenKind {
    match word {
        // Dense single-letter forms (`m`/`f`/`r`/`e`/`i`) stay Idents — soft
        // keywords in the parser so binders like `%i~xs` keep working.
        "module" => TokenKind::Module,
        "fn" => TokenKind::Fn,
        "let" => TokenKind::Let,
        "if" => TokenKind::If,
        "else" => TokenKind::Else,
        "while" => TokenKind::While,
        "for" => TokenKind::For,
        "in" => TokenKind::In,
        "record" => TokenKind::Record,
        "enum" => TokenKind::Enum,
        "pub" => TokenKind::Pub,
        "import" => TokenKind::Import,
        "match" => TokenKind::Match,
        // `spawn` is a soft keyword (ident) so `fn spawn_pane` / `fn spawn` can exist;
        // `spawn foo()` is recognized in the parser.
        "await" => TokenKind::Await,
        "true" => TokenKind::True,
        "false" => TokenKind::False,
        _ => TokenKind::Ident(word.to_string()),
    }
}

fn unescape(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            match chars.next() {
                Some('n') => out.push('\n'),
                Some('t') => out.push('\t'),
                Some('"') => out.push('"'),
                Some('\\') => out.push('\\'),
                Some('x') => {
                    let h1 = chars.next();
                    let h2 = chars.next();
                    match (h1, h2) {
                        (Some(a), Some(b)) => {
                            let mut hex = String::new();
                            hex.push(a);
                            hex.push(b);
                            if let Ok(v) = u8::from_str_radix(&hex, 16) {
                                out.push(v as char);
                            } else {
                                out.push('\\');
                                out.push('x');
                                out.push(a);
                                out.push(b);
                            }
                        }
                        _ => out.push_str("\\x"),
                    }
                }
                Some(other) => {
                    out.push('\\');
                    out.push(other);
                }
                None => out.push('\\'),
            }
        } else {
            out.push(c);
        }
    }
    out
}
