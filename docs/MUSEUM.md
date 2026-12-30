# Museum of errors (#968)

Wrong results that Lyn gave, why they happened, since when, a program that can be run, what it prints today, and the test that keeps each answer. `tests/dogfood/museum.lyn` reads the programs and the test paths from this page, runs them, and fails if a named test is gone.

The first four are #730, #731, #732 and #733, closed on 2026-12-24.

## #730 break in a long list

**Wrong result.** `lyn FILE` printed `4560`. The sum of 0 through 5 is `15`. With the `break` at the end of the body it printed `4656` instead of `21`. With 32 elements it printed `15`. `lyn prof` printed `15` and `21`.

**Why.** `lyn FILE` uses `src/host/x86_64/opt.S`. A `break` in a loop over a list longer than 32 was ignored, and the program still exited 0. `lyn qa` did not catch it. `lyn prof` uses only `jit.S` and printed the right value.

**Since when.** The sixteen-wide list loops landed in `6353735` (2026-12-23 09:06:18 -0600), `feat: loops of numbers sixteen rounds at a time, also with choices, lists and Floats`. The issue was opened 2026-12-23T19:12:17Z and measured the fault on main `a75505b` (2026-12-24T01:33:00Z). Fixed in `3c716ce` (2026-12-23 21:59:49 -0600), merged as `6a8ac79` (pull request #999). Closed 2026-12-24T04:52:42Z.

**Program.**

```lyn
m/q
f/main()>U/io{
  xs:=[]
  %i~range(0,100){xs=push(xs,i)}
  t:=0
  %x~xs{
    ?x>5{break}
    t=t+x
  }
  print(t)
}
```

```bash
lyn FILE
```

It printed:

```
15
```

**Test.** `tests/language/break_early.lyn`

## #731 break in a range

**Wrong result.** `lyn` printed `-288`. `lyn prof` printed `-1`. The second case (`s=2+z`, then `?z>0{break}`) printed `1` under `lyn` and `3` under `lyn prof`.

**Why.** Two causes, both in `src/host/x86_64/opt.S`. The first program has the same cause as the `break` of a list in #730: `.Lov_edge` did not clear the mark that says that a jump stays in the loop, so the vector code dropped the way out. The second has its own: `osink` moved the sum to a reader that nobody needs, and the way of the `break` went without it.

**Since when.** The same sixteen-wide loops as #730, from `6353735` (2026-12-23 09:06:18 -0600). The issue was opened 2026-12-23T19:12:20Z. Fixed in the same commit `3c716ce` (2026-12-23 21:59:49 -0600), merged as `6a8ac79`. Closed 2026-12-24T04:52:44Z.

**Program.**

```lyn
m/brk2
f/g(a:I)>I{
  s:=0
  %z~range(0,300){
    ?a!=z{break}
    s=s-1
  }
  ^s
}
f/main()>U/io{print(g(0))}
```

```bash
lyn FILE
```

It printed:

```
-1
```

**Test.** `tests/language/break_early.lyn`

## #732 compile crash

**Wrong result.** `lyn` and `lyn --aot` printed `lyn: internal error: signal 11` and then hung. `lyn prof` printed `0`. The program is valid and must print `0`.

**Why.** A value that nobody reads (`c`) was still rewritten by the optimizer, and the compile ended with signal 11. After the signal the process did not always exit. The hang was never shown: 230 direct runs, and 500 over four programs that crashed. The likely cause, not proved, was a core file of more than 8 GB.

**Since when.** The optimizer that compiles `lyn FILE` has been in `src/host/x86_64/opt.S` since `26e9d9a` (2026-12-22 16:27:00 -0600). The issue was opened 2026-12-23T19:12:22Z and measured the crash on main `0df1f2a`. Fixed in `bdb10a0` (2026-12-23 23:48:12 -0600), merged as `df44900` (pull request #1004). Closed 2026-12-24T06:09:16Z.

**Program.**

```lyn
m/crash
f/g(a:I,b:I)>I{
  c:=0
  s:=0
  %z~range(0,60){
    c=z*2
    ?c!=b{
      ?255>=0{c=c+1}
    }
  }
  ^s
}
f/main()>U/io{print(g(0,10))}
```

```bash
lyn FILE
```

It printed:

```
0
```

**Test.** `tests/language/not_read.lyn`

## #733 nested Float loops

**Wrong result.** `lyn` printed `3`. `lyn prof` printed `25`. A second nested Float case that should stay finite printed `-nan`.

**Why.** Nested loops that assign Float values returned a wrong number on the optimized path. Who reads them after the loop has two ways to come, and the optimized nested Float loops kept the wrong one.

**Since when.** Loops of Floats that wait for the round before, eight rounds in a row, landed in `bdc6496` (2026-12-23 11:06:33 -0600). The issue was opened 2026-12-23T19:12:24Z. Fixed in `bdb10a0` (2026-12-23 23:48:12 -0600), merged as `df44900`. Closed 2026-12-24T06:09:17Z. The finite nested case now prints `5.75`.

**Program.**

```lyn
m/fl
f/g(a:F,b:F)>F{
  c:=1.25
  s:=0.5
  t:=7.5
  %z~range(0,300){
    s=2.0
    t=s
    %j~range(0,3){
      s=((c+b)/0.1)
      b=1.25
      t=(t+c)
    }
  }
  ^s
}
f/main()>U/io{print(g(7.5,3.0))}
```

```bash
lyn FILE
```

It printed:

```
25
```

**Test.** `tests/language/nested_floats.lyn`
