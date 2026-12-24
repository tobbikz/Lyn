# Security

Lyn is young, and one person decides on it. No outside review has looked at any of it. This page says how to tell us of a hole, what is protected today and what
is not. [THREAT_MODEL.md](THREAT_MODEL.md) says the same from the other side: whom Lyn trusts.

## How to report

Use the button **Report a vulnerability** in the *Security* tab of the repository: <https://github.com/tobbikz/Lyn/security/advisories/new>. Only who takes care
of Lyn reads it. Do not write it in a public issue.

It is not decided how soon somebody answers, nor whether older versions get fixes: nothing is promised.

A good report has the program that shows it, `lyn --version`, the system, and what came out.

## What is protected today

Each line has the test that shows it: `lyn qa -k NAME`.

| What | Test |
|---|---|
| A place outside of a list, a whole number that does not fit, a division by zero, a function that calls itself for ever: an error with its place, not a wrong answer | `language`, `553` |
| `sql_eval`: the question does not run programs, write files or give orders to sqlite3 | `sql_eval_safe` |
| `pg_eval`: one question, only reading, in a transaction of the server that it cannot leave; a mistake is an error | `pg_eval_safe` |
| `sql_ask`, `pg_ask`: a value never is part of the question, whatever it has inside | `sql_ask` |
| HTTP: an answer whose length can be read in two ways, or in none, is an error | `http_lengths` |
| Archives (tar, zip, deb, gzip, bzip2, xz, zstd): no name leaves the folder; what is cut or changed is an error where the format has a sum | `hostile`, `packed` |
| Certificates: signature, dates, name, what each one may do, and revoked ones when there is a list or an answer of OCSP | `certificates`, `revoked`, `ocsp`, `known_answers` |
| Names of a map that come from outside cannot be chosen to make it slow | `map_names` |
| Files that wait on the disk are in a folder that only this user can open (`sys.own_tmp`) | `lang_slots` |

## What is not protected: the known holes

- **Our TLS and our cryptography have had no outside review**, neither the usual one nor the one for quantum computers (#599, #623). They give the same bytes as
  the published examples. That says nothing of what an attacker can measure or do. Do not trust them with what you cannot lose.
- **What comes from outside is not followed yet.** The marks `Tn`, `Inf` and `V` are of the types and not letters in the text (docs/MARKS.md, #833): nobody can
  write one, and nothing gives `V` but a function that says that it is a verifier. Until `--check` asks for them in the places that hurt, they stop nothing.
- **Effects are not a wall.** `/io`, `/fs`, `/net` and `/ffi` say what a function does, and nothing stops the program when it runs. Who calls our assembly or the system by address says `/ffi` (#764),
  and who gets a connection says `/net` (#767); after that, nothing looks at what is done there, and `/ffi` stays in the module that has it: who calls that module sees
  what its functions say of themselves.
- **There is no sandbox in Lyn, nor an emergency stop, nor a list of prompts that it refuses.** `sandbox_enter`, `cap_delegate`, `estop_interrupt`,
  `finance_kill_switch`, `refuse_autonomous_treat`, `sign`, `audit_verify` and others end the program with E330 and give no answer (#760). `mem_acl_ok` only
  says whether somebody may read: `mem_get` does not ask it.
- **Raw memory** (`ffi_*`, `mem_*`) is not looked at: see [docs/QA_DEBUG.md](docs/QA_DEBUG.md).
- **`sql_eval` can read files of this user**: `select data from fsdir('/etc/hostname')`. The safe mode of sqlite3 lets it.
- **`pg_eval` as a superuser is not a wall**: some functions of the server read and write files or go out by another connection (`pg_read_file`, `dblink`). Connect as
  somebody who may only read. With a password in `LYN_PG_DB`, others see it in the list of processes: use `PGPASSWORD` or `~/.pgpass`.
- **`sql_eval` and `pg_eval` take one text**, for questions that the program wrote whole. Who puts words of others in it lets them change the question: those go
  as values of `sql_ask` and `pg_ask`. Nothing stops who does not use them.
- **`sh_eval` runs a command of the system.** It refuses some letters (quotes, `;`, `|`, `&`, `$`), and not `>`. Never give it words of others: use `proc.run`,
  that has no shell.
- **`--safe-check` and `--hot-patch` run the program** (#806). To look without running it: `lyn --check`.
- **JSON with more than 20,000 lists or objects one inside of the other ends the program** in `json_parse` and `json_stringify`, with an error that says so
  (E324). `json_ok` answers `false` for it: a server that must go on asks first (#752).
- **No limit** on how much an archive opens, on a body that comes in pieces, nor on the whole time of a slow server. A TLS connection that is cut without its goodbye
  looks as if it had ended well.
- **What `--aot`, `lyn build` and `lyn seed` make is not signed.** `lyn seed` prints a SHA-256: it says that two files are the same, not who made them. On
  Windows an antivirus may take such files away (#961); we do nothing so that it does not see them.
