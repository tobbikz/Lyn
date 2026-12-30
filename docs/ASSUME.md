# Assumptions in sight (#992)

`assume(x)` is of the language: it gives x as `Inf`, a guess (docs/MARKS.md). Code says with it what it takes as true without proof,
and with a note, why, and how to test it:

```
r:=assume(21)   // assume: the tax office keeps 21 for this year | check: r>=0 and r<=100
```

The note may be in the line or in the line above. With this `tax.lyn`:

```
m/tax
f/report_name(s:Tn[S])>V[S,path]{
  assert(str_contains(s,"/")==false and s!="")
  ^str_concat("/srv/tax/",s)
}
f/rate_of(year:I)>I{
  r:=assume(21)   // assume: the tax office keeps 21 for this year | check: r>=0 and r<=100
  ^r
}
f/main()>U/io,fs{
  rate:=rate_of(2026)
  print(str_concat("rate ",str_int(rate)))
  // assume: the folder name of the office does not change
  name:=assume("office.txt")
  w:=write_file(report_name(name),"x")
  limit:=assume(5000)
  print(str_int(limit))
}
```

`lyn assume PATH..` lists all of them. The run of `tax.lyn` printed:

```
/tmp/lyn_docs1114/as/tax.lyn:7 in rate_of: assume(21)
  reason: the tax office keeps 21 for this year
  check at run time: r>=0 and r<=100 (lyn assume --run /tmp/lyn_docs1114/as/tax.lyn)
  rate_of gives it back at line 8: who calls it gets an Inf
  it reaches print at line 12: what gets there is Inf, a guess
/tmp/lyn_docs1114/as/tax.lyn:14 in main: assume("office.txt")
  reason: the folder name of the office does not change
  check at run time: none written (| check: EXPR, when it can be tested)
  it reaches write_file at line 15 through the verifier report_name: Verified there for that use, because the program says so; the verifier does not say that it takes an assumption
  the verifier report_name as V[S,path] makes it Verified at line 15: the program says so there; the verifier does not say that it takes an assumption
/tmp/lyn_docs1114/as/tax.lyn:16 in main: assume(5000)
  reason: none written: say it in a note, // assume: REASON
  check at run time: none written (| check: EXPR, when it can be tested)
  it reaches print at line 17: what gets there is Inf, a guess
3 assumptions, 1 with a check, 1 without a reason
```

It ends with 1 when one has no reason, or when a verifier does not say that it takes an assumption.

## A result that depends on one is not Verified without saying it

What is made of an assumption is `Inf`, and the mark follows it through functions and returns. Where a Verified value is wanted (a
path, SQL, a command, an address), `lyn --check` says E340 until a verifier of the program looks at it: that verifier is where the
program says it. The list shows, for each one, where its value goes (`source.follow`, docs/SOURCE.md), which results get an `Inf`,
and which verifier makes it Verified, and where. A verifier that makes a value Verified without a comment that names the assumption
is reported: the letter of a verifier is not enough. `x:=f(assume(1))` is followed. `lyn assume` also reads the modules that PATH.. takes with `i/`, so
`lyn assume app.lyn` lists an assumption of `rates.lyn` and follows it into `app.lyn`. The run of that pair printed
`it reaches print at /tmp/lyn_docs1114/asmod/app.lyn:5`. `tests/cmd/assume_one.lyn` lists the caller alone and together
with the module.

## A check at run time, when it can be tested

`| check: EXPR` is Lyn, with the names that the line has. `lyn assume --run FILE [ARG..]` runs a copy of FILE with `assert(EXPR)`
after the last `assume(..)` of each line that has a check, so a one-line function and a second `assume` on the same line still run.
Checks of imported modules run too. When one is broken, the program stops, and it says which one and why:

```
lyn: assert failed: false (in fn tax2.rate_of) at /tmp/lyn_docs1114/as/tax2.lyn:7
  called from tax2.main at /tmp/lyn_docs1114/as/tax2.lyn:11
lyn assume: the assumption of /tmp/lyn_docs1114/as/tax2.lyn:7 is broken: the tax office keeps 21 for this year (check: r>=0 and r<=100)
```

Line 1 of a report is not taken as line 12. Without `--run` nothing is checked, and the program is as fast as before. FILE does not change.

## What it does not see

An assumption that is not written with `assume(..)`. A file that is not in PATH.. is not read for the follow.

Test: `tests/cmd/assume_one.lyn`.
