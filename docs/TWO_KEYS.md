# Two keys (#971)

One mistake, or one stolen account, should not be enough to erase everything. A dangerous operation can ask for two approvals, at least one from
a person.

## The rules

- **For that operation and those data.** An approval names the operation and keeps the sha256 of the data: of the raw bytes of the file when
  `--file` is given, else of the text. A missing file, or a folder, is refused. An approval of `drop`, of other data, or of the same file after
  it changed, does not count.
- **It expires.** It lasts `--days N` (1 when not said, at most 3650) from the day it was given; after its last day it does not count. The day of
  today is that of the clock. `--date DAY` is the clock of `lyn keys`. `approve.ask` does not read `LYN_DATE`.
- **Two identities, one a person.** An identity says what it is: `person:ana` or `agent:bot`. `person:Ana`, `person: ana` and `person:ana` are
  the same identity. The name is letters, digits, `_`, `.` and `-`. Two agents are not enough.
- **The same identity cannot approve twice** the same operation of the same data while its approval stands.
- **Both are written in the record**, `$LYN_KEYS` or `lyn-keys`: each approval when it is given, and one `used` line with both identities when the
  operation goes. Used approvals do not count again: the next time takes two new ones. The record is locked with a kernel lock while it is read
  and written, so two uses at the same time cannot both use the same pair, and a crash releases the lock. The new record is written beside the
  old one and then replaces it. A line that is not well formed is refused. A line of an unknown kind is kept and is not counted.

The sample with `--date 2026-12-26` wrote:

```
approval	person:ana	erase	1d1c91d15ace6e21ea5f551e16e717f326992bdf800f6696628859be29b906bf	2026-12-26	2026-12-28
approval	agent:bot	erase	1d1c91d15ace6e21ea5f551e16e717f326992bdf800f6696628859be29b906bf	2026-12-26	2026-12-27
used	person:ana,agent:bot	erase	1d1c91d15ace6e21ea5f551e16e717f326992bdf800f6696628859be29b906bf	2026-12-26	2026-12-26
```

## From the terminal

```
lyn keys approve person:ana erase rows.csv --file --days 2 --date 2026-12-26
lyn keys approve agent:bot erase rows.csv --file --date 2026-12-26
lyn keys show erase rows.csv --file --date 2026-12-26       # the approvals that count now
lyn keys use erase rows.csv --file --date 2026-12-26        # 0 and both used up, or 1 and why not
```

That run printed `approved by person:ana: erase of rows.csv, until 2026-12-28`, then the same for `agent:bot` until `2026-12-27`, then
`approval of person:ana taken under the lock`, `approval of agent:bot taken under the lock`, and
`two keys: erase may go; taken under the lock: person:ana,agent:bot; both approvals are written in book and used up`.

An unknown option is refused. `check` is not a command: the one that takes the approvals is `use`.

## In a program: `std/approve.lyn`

```lyn
i/approve
f/main()>U/io,fs{
  approve.ask("erase","rows.csv")
  erase_all()
}
```

`approve.ask` hashes the text. `approve.ask_file` hashes the raw bytes of the file. They let the program go on only with the two keys, say who
approved, and write them as used; else they stop with why. The day is that of the clock.

## What it does not do

- It does not prove who an identity is: `person:ana` is what was written. Who may write the record decides who can approve; keep it where an
  agent cannot write, or sign it.
- The clock of the computer can be moved forward. A day before the last day this record saw is refused: `lyn keys` printed `the clock went back from 2026-12-31 to 2026-12-30`, and the approval was not written. `--date` is the clock of a test, and that check is not applied to it. Moving the clock forward still ends an approval early.

#894 asks for one recorded human approval; #892 is an audit trail of verification.
