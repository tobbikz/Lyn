# Two keys (#971)

One mistake, or one stolen account, should not be enough to erase everything. A dangerous operation can ask for two approvals, at least one from
a person.

## The rules

- **For that operation and those data.** An approval names the operation and keeps the sha256 of the data: of the file when the data are a path,
  else of the text. An approval of `drop`, of other data, or of the same file after it changed, does not count.
- **It expires.** It lasts `--days N` (1 when not said) from the day it was given; after its last day it does not count. The day of today is
  `LYN_DATE` (a fixed clock, `2026-12-27`), or that of the computer.
- **Two identities, one a person.** An identity says what it is: `person:ana` or `agent:bot`. Two agents are not enough.
- **The same identity cannot approve twice** the same operation of the same data while its approval stands.
- **Both are written in the record**, `$LYN_KEYS` or `lyn-keys`: each approval when it is given, and one `used` line with both identities when the
  operation goes. Used approvals do not count again: the next time takes two new ones.

```
approval	person:ana	erase	1d1c91d1…	2026-12-26	2026-12-28
approval	agent:bot	erase	1d1c91d1…	2026-12-26	2026-12-27
used	person:ana,agent:bot	erase	1d1c91d1…	2026-12-26	2026-12-26
```

## From the terminal

```
lyn keys approve person:ana erase rows.csv --days 2
lyn keys approve agent:bot erase rows.csv
lyn keys show erase rows.csv       # the approvals that count now
lyn keys check erase rows.csv      # 0 and both used up, or 1 and why not
```

## In a program: `std/approve.lyn`

```lyn
i/approve
f/main()>U/io,fs{
  approve.ask("erase","rows.csv")
  erase_all()
}
```

`approve.ask` lets the program go on only with the two keys, says who approved, and writes them as used; else it stops with why.

## What it does not do

- It does not prove who an identity is: `person:ana` is what was written. Who may write the record decides who can approve; keep it where an
  agent cannot write, or sign it.
- The clock of the computer can be moved. `LYN_DATE` is for tests and for a record that is checked on another day.

#894 asks for one recorded human approval; #892 is an audit trail of verification.
