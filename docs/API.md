# API: a public function that accepts less (#1009)

A public function can start to accept less than before, and a program that already called it breaks without a named change. `lyn api FILE` saves the public heads as `FILE.api`: `app.lyn` gives `app.api`. `lyn --check FILE` compares them when that file is there.

```bash
lyn api app.lyn                 # writes app.api
lyn --check app.lyn             # fails when a public function accepts less
```

Accepts less: the function is gone, the number or the types of its parameters changed, the return is another type, it asks for a new effect, or it has a new or a stricter `@pre`. A rename of a parameter is not that, also when `@pre` uses the name. A widened simple bound, as `n>5` to `n>0`, is not that. The message names the function. The same change, named in the source as `// accepts less: NAME because ...`, passes. A private function may change. Without `app.api`, `--check` does not look: ordinary `--check` costs nothing.

A saved file that is not six fields separated by tabs is refused. `lyn api` does not save a file that `lyn --check` does not take. `--check` runs `lyn api --check FILE`. When that command cannot start, `--check` says why and ends with 1. A file named `api` in the folder wins, as with every command: `lyn ./api` runs that file. `--check` still compares, because the saved-API check starts from `LYN_ROOT`.

`lyn api app.lyn` printed `saved app.api`. `lyn --check app.lyn` of the same heads printed `check ok`. After `greet` took a second parameter, `lyn --check app.lyn` printed `lyn: greet accepts less than the saved version (parameters)` and ended with 1. With `// accepts less: greet because the caller now sends two texts` in the source, the same `--check` printed `check ok`.

#954 is the stability promise. This page is only the check.

Test: `tests/language/accept_less.lyn`.
