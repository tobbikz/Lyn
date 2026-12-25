# Option and Result (#709, #710)

What the owner approved on 2026-12-24. This is the design.

`Ok`, `Err`, `Some`, `None`, the match and the `?` that hands an error up are there already and stay as they are. What is missing is that Lyn looks at how they are used.

1. **A result is opened before it is used.** `price("pen")+1`, where `price` gives `Result[I,S]`, is an error at `--check`. Today `price("pen")+price("car")` prints 0.
   It is opened by a match, by `?`, or by `or_else`.
2. **What the head promises is what comes out.** In a function that says `>Result[I,S]`, `Ok("three")` and `Err(5)` are errors. `Option[I]` the same.
3. **A match says all the cases**: `Ok` and `Err`, `Some` and `None`. One that is missing is an error. `_>{}` says that the rest does not matter.
4. **A result that nobody looks at is an error**: a call of a function that gives `Result`, alone in a line. An error, not a warning.
5. **`or_else(x,other)`** gives what is in `Ok` or `Some`, or `other`, that has the same type. `other` is worked out only when it is needed, if that is cheap to make.
6. **The `null` of a JSON is not 0.** A sum, a comparison of order or a condition with it ends with an error that says the line, when the type is not known before.
   `null==""` stays false, and `null==0` becomes false.
7. When `--check` does not know the type, it does not refuse; what runs has to end with an error, and never give a number that is false.
8. A program that uses none of this does not pay anything.

9. **The same for a type of the program** (`e/Shape{Dot Pt(I)}`, #709): a match says all its cases, or has `_`. An arm that the type does not have (`Some` over a `Result`) is an error.
10. **`?` never loses a failure**: in `main`, or in a function whose head gives no `Result` or `Option`, it is an error at `--check`. Today `x:=f()?` in `main` ends the program with 0 and says nothing.
11. **`sys.int(s)>Option[I]`** says if a text is a number. `json_parse` of `""` and of a text that is no JSON gives `None`, and `None` is no number.
12. `print` and `==` of two results stay. `json_stringify` of a result is refused, as `Ok` and `Err` would look the same.
13. **`V[S]` in a head without a use** promises nothing (#753): it is an error that says to write the use. `Option[V[S,path]]` and `Result[V[S,path],S]` in a head make a verifier.
14. A note in the docs says what `#e{..}` and `e/Name{..}` do, with examples that a test runs (#709): [MATCH.md](MATCH.md).

11 (sys.int), and closing #754 to #759 and #765 with the cost of the marks at the start, were approved on 2026-12-24 too.
15. **`net`, `web`, `http` and `ai` give a `Result`** in place of `-1` and `"0"` (#710, approved on 2026-12-24 too): `#web.fetch("GET",url,[],"",5000){Ok(p)>{print(p.body)} Err(e)>{print(e)}}`.
    The reason is in the `Err`, and nobody has to ask for it apart. A page that answers 404 is an answer: `Ok`, with its status, that is a number.
