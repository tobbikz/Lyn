# Names: one function for what is repeated (#985)

`lyn names FILE [TEST..]` finds the pieces of code of 3 lines or more (`--min K`) that FILE repeats, shows each place and how many
lines one function for them saves, and proposes that function when it can write it.

The sample `shop.lyn` of `tests/cmd/names_one.lyn` printed:

```
repeated 3 times, 3 lines each: shop.lyn:3-5, shop.lyn:11-13, shop.lyn:16-18; one function saves 1 lines
  proposal: f/name_total(name:S,total:I)>U/io  called as name_total(name,total)
repeated 3 times, 4 lines each: shop.lyn:20-23, shop.lyn:24-27, shop.lyn:28-31; one function saves 3 lines
  no proposal: it changes n, which its function has: a function cannot change it there
nothing was changed: --yes writes the proposals, when the tests give the same after it
```

## What counts

Two lines are the same when they are the same without the spaces at their ends. Empty lines, notes, heads and lines that are only a
brace do not count. A piece is the longest one whose braces close inside it. The lines saved are those of the places, less one call
for each, less the function (its lines, its head and its `}`). A piece that would not save lines is shown, and not proposed.

## The proposal

The function takes the names that the piece uses and does not make. Their types come from a parameter, from `name:=` with a text, a
number or `true`/`false`, from the return of a call (a function of the file, or a std function such as `str_len`), from another name
whose type is known, or from arithmetic. A piece that makes one name that the function uses after it becomes a function that gives
that name back (`z:=y_z(x)`). Its effects are those of the functions where it is. Its name comes from what the piece calls, makes or
takes; `--name NAME` gives another. There is no proposal, and it says why, when the piece:

- returns from its function (`^`);
- changes a name that its function has (`n=n+1`);
- makes more than one name that its function uses after it;
- uses a name whose type is not written where Lyn can read it, or that has another type in another place;
- is not inside a function.

## It changes nothing without a yes

Without `--yes` nothing is written. With `--yes`, each place becomes one call and the functions go at the end of FILE; then
`lyn --check FILE` has to pass, and each TEST (and FILE, when it has `main`) has to give the same output and exit as before. If not,
FILE is put back as it was, and it says which one gave something else. Without a test and without `main`, it does not write.

Test: `tests/cmd/names_one.lyn`.
