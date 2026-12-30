# Audit: what a program trusts (#848)

`lyn audit FILE` lists FFI uses, verification points, run-time contracts, the effects of `main`, and the permissions of each import. Imports are followed beside the file, then `std/`, then `src/lang`. `--json` prints the same facts as JSON. The reading is `std/source.lyn`.

This is not `audit_append` or `audit_verify`.

A program with `i/sys`, a verifier, `@pre`, and `ffi_call` printed:

```text
ffi: /tmp/lync/old/s1110/aud/one.lyn:12 ffi_call | /tmp/lync/old/s1110/aud/one.lyn:12 ffi_sym | /tmp/lync/old/w1110/std/sys.lyn:7 ffi_call | /tmp/lync/old/w1110/std/sys.lyn:7 ffi_sym | /tmp/lync/old/w1110/std/sys.lyn:9 ffi_int | /tmp/lync/old/w1110/std/sys.lyn:9 ffi_sym | /tmp/lync/old/w1110/std/sys.lyn:142 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:142 ffi_get | /tmp/lync/old/w1110/std/sys.lyn:194 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:201 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:203 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:212 ffi_put | /tmp/lync/old/w1110/std/sys.lyn:213 ffi_put | /tmp/lync/old/w1110/std/sys.lyn:228 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:229 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:248 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:253 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:256 ffi_get | /tmp/lync/old/w1110/std/sys.lyn:263 ffi_get | /tmp/lync/old/w1110/std/sys.lyn:264 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:379 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:382 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:439 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:442 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:443 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:469 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:471 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:472 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:478 ffi_mem | /tmp/lync/old/w1110/std/sys.lyn:479 ffi_put | /tmp/lync/old/w1110/std/sys.lyn:482 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:483 ffi_free | /tmp/lync/old/w1110/std/sys.lyn:489 ffi_get | /tmp/lync/old/w1110/std/sys.lyn:489 ffi_sym | /tmp/lync/old/w1110/std/sys.lyn:491 ffi_get | /tmp/lync/old/w1110/std/sys.lyn:493 ffi_str | /tmp/lync/old/w1110/std/sys.lyn:495 ffi_get
verify: /tmp/lync/old/s1110/aud/one.lyn:3 path_of V[S,path] | /tmp/lync/old/w1110/std/sys.lyn:296 below V[S,path] | /tmp/lync/old/w1110/std/sys.lyn:302 beside V[S,path] | /tmp/lync/old/w1110/std/sys.lyn:351 above V[S,path]
contracts: /tmp/lync/old/s1110/aud/one.lyn:8 @pre{n>=0}
effects: io,fs,ffi
permissions: num  | sys io,ffi,fs
```

`--json` printed one object with keys `ffi`, `verify`, `contracts`, `effects` and `permissions`. The `ffi` list began with `/tmp/lync/old/s1110/aud/one.lyn` line 12 `ffi_call`.

Test: `tests/cmd/audit_one.lyn`.
