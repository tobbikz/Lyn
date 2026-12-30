# Audit: what a program trusts (#848)

`lyn audit FILE` lists FFI uses, verification points, run-time contracts (`@pre`, `@post`, `@fuel`), the effects of `main`, and the permissions of each import. Imports are followed beside the file, then `std/`, then `src/lang`. The root of this binary is found without `LYN_ROOT`: the walk starts at the executable and looks for `std/sys.lyn`. An import that is not found is named `unresolved`. `--json` prints one object; each finding is `{file,line,what}`. The reading is `std/source.lyn`.

Only what `main` reaches is listed. A `std` module is one summary line. Each finding is one line, and an FFI use names the C symbol when `ffi_sym` writes it. A contract written only in a comment is ignored. There is no package permission file in this tree (#764 and #756 asked for effects and for `verify_gate`; both issues are closed). Each dependency is listed with the effects of the functions that this program actually uses from it.

This is not `audit_append` or `audit_verify`.

A program named `one.lyn`, with `i/sys`, a verifier, `@pre`, `@fuel`, and `ffi_call`, printed this from `lyn audit one.lyn`:

```text
ffi: one.lyn:12 ffi_call getpid
ffi: one.lyn:12 ffi_sym getpid
verify: one.lyn:3 path_of V[S,path]
contracts: one.lyn:7 @pre @fuel
effects: io,fs,ffi
permissions: num 
permissions: sys io,ffi,fs
```

`lyn audit --json one.lyn` printed:

```text
{"ffi":[{"file":"one.lyn","line":12,"what":"ffi_call getpid"},{"file":"one.lyn","line":12,"what":"ffi_sym getpid"}],"verify":[{"file":"one.lyn","line":3,"what":"path_of V[S,path]"}],"contracts":[{"file":"one.lyn","line":7,"what":"@pre @fuel"}],"effects":["io","fs","ffi"],"permissions":["num ","sys io,ffi,fs"],"unresolved":[]}
```

`json_parse` of that line succeeds.

Test: `tests/cmd/audit_one.lyn`.
