# Museum of errors

Wrong results that Lyn gave, and the test that keeps them from coming back.

## #730 break in a long list

A `break` in a loop over a list of more than 32 elements was ignored. The sum of 0 through 5 is 15. Since the optimizer fix, `tests/language/break_early.lyn` prints 15 for that list.

## #731 break in a range

A `break` in a loop over `range` gave a wrong number. `g(0)` must print -1. `tests/language/break_early.lyn` covers the range break.

## #732 compile crash

A valid program ended with signal 11 while it was compiled. It must print 0. `tests/language/not_read.lyn` keeps that program.

## #733 nested Float loops

Nested loops that assign Floats printed 3. The answer is 25. `tests/language/nested_floats.lyn` prints 25.
