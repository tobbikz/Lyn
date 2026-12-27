# The value before the call

In `@post`, the result is `ret`.

A design for the value a parameter had before the call: write `old n` for the value of `n` at entry. Example: `@post{ret>=old n}`.

This is a design only. The owner has not approved it, and Lyn does not read `old`.
