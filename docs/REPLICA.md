# Exact replica (#975)

A result of years ago should be possible to make again. `lyn replica save` writes one file with the program, its modules, its data, the version of
Lyn and the result; `lyn replica check` runs it again and compares.

```
lyn replica save sum.lyn sum.rep data.csv
lyn replica check sum.rep
```

## The file

Text, the same bytes for the same program and data: no date, no folder, no name of the computer or of the person.

```
lyn replica 1
version lyn 1.10.0-wave5-kits
chance none
exit 0
file sum.lyn 2b876b37… 113
file helper.lyn c18d57f7… 46
file data.csv e7a9d944… 7
result 084c799c… 3

(the files, one after another, and the result)
```

The modules are those that the program takes with `i/` and that are beside it; the data are those named after `OUT`. Each file is kept by its name,
its sha256 and its size.

## What it guarantees

- **Same bytes.** Saved from two folders, with another `HOME`, `TZ`, `LANG`, user, name of the computer and no network, the replica has the same
  bytes (`tests/cmd/replica_one.lyn`, and by hand in a `bwrap` system with uid 4242, hostname `other-box` and an empty environment: the same
  sha256). `save` runs the program twice in a folder of its own and refuses when the two results differ.
- **Time, chance and network are forbidden or recorded.** A call of time (`now_ms`, `sys.now`, `sleep_ms`), of the network (`http_get`, `net.`,
  `web.`, `http.`, `dns.`, `tls.`, `ai.ask`, `pg_*`) or of another program (`proc.`, `sh_eval`) in the program or its modules is refused, with file
  and line. Chance (`random_int`, `sample_*`, `measure`) is refused unless the program writes `random_seed(N)`; then the seed is recorded.
- **A changed file is noticed.** `check` takes each file by its size and compares its sha256: it names the file that changed, the result too, and
  bytes that are more or less than those named. A replica made with another Lyn says both versions.
- **Personal data and secrets are warned**, with file and line and never the value: words of secrets (password, token, private key…), the home
  folder, what looks like an e-mail, the name of the user, and the value of any variable of the environment that is in a file.

## What it does not guarantee

- A second computer was not tried. Every test here ran on one computer; the `bwrap` system shares its kernel, processor and Lyn binary.
- The check of time and network looks at the names in the program and its modules, not at what a module of `std` does inside.
- Only files of text: a file with a zero byte is cut there when it is read.
- Two Lyn versions can give two results: the version is recorded, not kept. #792 pins the version of a project.
