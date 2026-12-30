# Limits

**Limits.** x86_64 only (Linux and Windows); macOS waits for the runtime port. A text ends at its first NUL byte. `recursion_limit_get()` is 1,024; a call of `down(2045)` printed `0`, and `down(2046)` ended with `E506: recursion limit`. Anything from outside stays tainted until a verifier lets it through.

**What a release does not break.** There is no such promise yet.
