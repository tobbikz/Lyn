# Constrained decode grammar (F-TL-13 S8)

| CLI | Meaning |
|-----|---------|
| `lyn --grammar gbnf` | emit dense-subset GBNF |
| `lyn --grammar gbnf --reject <file>` | accept/reject sample by grammar alone (E530) |

```bash
lyn --grammar gbnf --reject corpus/grammar/legal_dense.lyn    # accept
lyn --grammar gbnf --reject corpus/grammar/illegal_markdown.txt  # E530
```

Evidence: `crates/lyn/src/grammar.rs` · `grammar::tests::rejects_markdown_accepts_dense`.
