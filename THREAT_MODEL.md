# Threat model

What Lyn trusts, what it promises, and what it does not. It has no proof behind it: what is promised is what a test shows, and the test is named. The holes are in
[SECURITY.md](SECURITY.md) too, with how to report one.

## Who is on which side

- **Trusted:** who writes the program and who runs it. A Lyn program can do all that its user can: Lyn is no cage for programs of others. Do not run one that you
  would not run as a shell script.
- **Not trusted:** what the program gets while it runs. The answer of a server, a certificate, an archive, a JSON, the names in a map, and what another user of the
  same computer leaves in `/tmp`.
- **In between:** the text of a query. `sql_eval` and `pg_eval` limit what it can do, and it is for the program to write it whole. What comes from outside goes
  as a value of `sql_ask` or `pg_ask`.

## What has to be right for the rest to be right

| Part | Where | Who has looked at it |
|---|---|---|
| The system and the processor | outside | we take them as they are |
| Reading and checking a program | `src/front/` | our tests |
| Making machine code, and the optimizer | `src/host/x86_64/jit.S`, `opt.S`, `recs.S` | our tests; programs at random, with and without the optimizer (`two_paths`) |
| Memory and its collector | `gc.S`, `words.S`, `core/` | our tests; `LYN_GC_STRESS=1` |
| Archives, HTTP, JSON | `unpack.S`, `std/pack.lyn`, `std/http.lyn`, `json.S` | our tests; a fuzzer for archives and certificates, that is not in this repository |
| TLS, certificates, cryptography | `std/tls.lyn`, `x509.lyn`, `big.lyn`, `pqc.lyn`, `crypt.S` | published examples (`known_answers`, `crypto`, `pqc_same`). **Nobody from outside** (#599, #623) |
| The Lyn that builds Lyn | `std/x86.lyn` | the same text gives the same bytes. Who changed that first Lyn could change the next ones |
| `sqlite3` and `psql` | outside, the ones in `PATH` | we call them and do not bring them. Who can change `PATH` chooses which ones |
| The list of authorities | the one of the system, or `ca` | we take it as it is |

## What is promised

On Linux x86-64, with the optimizer and without it. Windows runs the same code, and the README says how far it was tried there.

1. A place outside of a list, a sum that does not fit and a division by zero end the program with an error and its place (`553`, `tests/language`).
2. What comes in an archive is not written outside of the folder that was given (`hostile`). A link that it brings may point anywhere: who follows it later goes
   there.
3. With `web.fetch` and `web.save`, `https` is only with a certificate that an authority of the system signed for that name, and a redirection never goes from
   `https` to `http` (`certificates`, `tls_refusals`, `web_save`).
4. A query for `sql_eval` runs no program and writes no file (`sql_eval_safe`). One for `pg_eval` changes nothing in the database (`pg_eval_safe`; that part needs
   a server, and `lyn qa` alone does not have one).
5. A value of `sql_ask` or `pg_ask` does not change the question (`sql_ask`).
6. `proc.run` starts a program without a shell: an argument is one argument (`processes`).

## What is not promised

- That a program of somebody else does no harm. Effects (`/io`, `/fs`, `/net`, `/ffi`) are what a function says of itself, looked at before it runs, and who has `/ffi`
  can do anything (#764).
- That a text from outside does no harm. It cannot get to a path, SQL, a command, a program or a page without a verifier (#833, docs/VERIFY.md); that the verifier is right,
  and what is done in other places, as the network, is of the program.
- That raw memory is used well (`docs/QA_DEBUG.md`), or that functions of C are called with what they want.
- That secrets leave no trace. The keys of TLS are in a process of their own, that wipes most of them after use; a password in a text of your program is not.
- That nothing can be learned from how long our cryptography takes. The steps with a secret were written to take always the same, and nobody has measured it.
- That the program ends, or that it uses little memory, when what comes from outside is made for that. For some things there is a limit (the headers of HTTP, a
  message of TLS, the names of a map); for others there is none (what an archive opens, a body in pieces). JSON has one, 20,000 one inside of the other, `json_ok` says `false` of more, and `json_parse` ends the program with an error (#752).
- That a file is ours. Nothing that Lyn makes is signed.
- Anything against who already is this user, or is root.

## Known holes

| Hole | Where to look |
|---|---|
| Ways around the marks that are known | `docs/MARKS.md`, at its end |
| There is no sandbox, no emergency stop, no signature nor audit that proves anything: those names end the program with E330 | `docs/BUILTINS.md`, #760 |
| Effects can be gone around by who says `/ffi` | #764 |
| `--safe-check` and `--hot-patch` run the program | #806 |
| `fsdir` reads files in `sql_eval`; a superuser in `pg_eval` | the comments in `src/host/x86_64/kits.S` |
| JSON with too much inside ends the program in `json_parse`, with an error; `json_ok` tells before | `src/host/x86_64/json.S`, `json_deep` |
| Raw memory | `docs/QA_DEBUG.md`, "Nothing protects raw memory" |
| A TLS connection that is cut looks as if it ended well | `std/tls.lyn`, `pump` |
| A file in `/tmp` with a fixed name: `lyn_wire_inbox.jsonl` | `src/front/x86_64/fe.S` |
| `sh_eval` lets `>` and any command go | `src/host/x86_64/kits.S`, `kit_safe` |
| Files taken away by an antivirus on Windows | #961 |
