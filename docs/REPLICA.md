# Exact replica (#975)

A result of years ago should be possible to make again. `lyn replica save` writes one file with the program, its modules (those of
`std` too, named `std/NAME.lyn`), its data, the version and the hash of Lyn and the result; `lyn replica check` runs it again and compares.

```
lyn replica save sum.lyn sum.rep data.csv
lyn replica check sum.rep
```

## The file

The head is text. After a blank line come the bytes of each file, then the bytes of the result. The same program and data give the
same bytes: no date, no folder, no name of the computer or of the person. The whole head is hashed.

The save of `sum.lyn` with `helper.lyn` and `data.csv` wrote this head:

```
lyn replica 3
version lyn 1.10.0-wave5-kits
lyn ed8f6df8fd1978f2b1137c92127f4f9fd3c2139c3f9f2f28d36240c50f7735ae
chance none
exit 0
args 
env empty
file sum.lyn 2b876b37c3db1f4a6df37a9accec8bc0c831e08d57b9ac2f739e6cfe587fa0cb 113
file helper.lyn c18d57f748d8bebe57624e5532ece0e0f199a78286a78e22fbd0dedfa31c7e6b 46
file std/sys.lyn 9f23cd540a76b2a3e7c482f08ba3c6667549f15fcfbb2f63983927d2f2bf1fe9 15093
file data.csv e7a9d9446c622f471550c6ece8ae2a36bbd2e44082e588a01393f267c3fa3299 7
result 084c799cd551dd1d8d5c5f9a5d593b2e931f5e36122ee5c793c1d08a19839cc0 3
head 3c2681ac14ac76d67a85b36631b9465aa1865dfa9d58b5aa64bf6b6e34ceb844
```

`lyn replica check` of that file printed `replica: same bytes: 4 files and the result (3 bytes, exit 0)`.

The modules are those that the program reaches with `i/`, theirs, and those of `std` and of `src/lang`. An unused `i/` is left out. The data are those named after
`OUT`; a relative subfolder is kept. Each file is kept by its name, its sha256 and its size. A negative length, an unknown or missing header line, two files of the same name, and a name with a space are refused. A file with a zero byte is kept whole: `read_file` would cut it, so
the replica reads with `sys.all`. The Lyn binary itself is not inside the replica (it is hundreds of kilobytes); its sha256 is.

## What it guarantees

- **Same bytes.** Saved from two folders, with another `HOME`, `TZ` and `LANG`, the replica has the same bytes. Each run uses `lyn env -i` and an empty environment. The second side of
  `tests/cmd/replica_one.lyn` is not a second computer: it is `bwrap` with hostname `other-box`, uid 65534, `HOME=/tmp/other`,
  `TZ=Pacific/Honolulu`, `LANG=C`, an empty environment otherwise, and no network. When `bwrap` or user namespaces are not there, the test saves again with `lyn env -i`. The same test also builds a second Lyn from these
  sources (`lyn build`) and saves and checks with that binary: the two Lyn files had the same sha256
  `ed8f6df8fd1978f2b1137c92127f4f9fd3c2139c3f9f2f28d36240c50f7735ae`, and the replica had the same bytes. There is no second physical
  machine here, and nothing was run over ssh. `save` runs the program twice in a folder of its own and refuses when the two results differ. A failed or timed-out run is not saved. An existing OUT is not overwritten.
- **Time, chance and network are forbidden or recorded.** A call of time (`now_ms`, `sys.now`, `sleep_ms`), of the environment (`env_get`, `sys.environment`), of `sys.cwd`, `sys.pid`, `args`, stdin (`sys.lines`, `read_file("-")`), of the network (`http_get`,
  `net.`, `web.`, `http.`, `dns.`, `tls.`, `ai.ask`, `pg_*`) or of another program (`proc.`, `sh_eval`) in the program or in a module
  it reaches is refused, with file and line. Chance (`random_int`, `sample_*`, `measure`) is refused unless the
  program writes `random_seed(N)` in code, not in a comment; then the seed is recorded. `c("time")` is looked at on the line, not after blanking. A head of a function is not scanned as a call: only the body. Std modules are scanned for the functions the program reaches, not whole.
- **A changed file is noticed.** `check` takes each file by its size and compares its sha256: it names the file that changed, the
  result too, the head, and bytes that are more or less than those named. A replica made with another Lyn says both versions and both hashes. `check` applies the same rules again, and the run of `check` starts with `confine.hold()`, so a foreign replica cannot act. Without `LYN_ROOT`, std is found by walking up from the Lyn binary.
- **Personal data and secrets are warned** before the file is written, with file and line and never the value: words of secrets (password, token, private key…),
  what looks like an e-mail, a card number, a phone number, a token shape, and the value of any variable of the environment that is in a
  file. Std modules are not scanned for that. A binary file is not scanned as text.

## What it does not guarantee

- A second physical computer was not tried. The `bwrap` system shares this kernel and this processor. The second Lyn was built on
  this same computer from these same sources.
- Two Lyn versions can give two results: the version and the hash are recorded, and the binary is not kept. #792 pins the version of
  a project.
- The output of the program is kept as the text that `proc.run` reads.

Test: `tests/cmd/replica_one.lyn`.
