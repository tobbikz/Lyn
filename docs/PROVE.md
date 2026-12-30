# Prove a range at check time (#697)

`lyn --check FILE` and `lyn prove FILE` say `proved`, `failed`, or `checked at run time` for an integer range, a list index, `@pre`, or `@post` that the text decides. A value that is not known stays until the run. It never says `proved` when it is not.

A proved `@pre`:

```lyn
m/good
f/small(n:I)>I @pre{n<3}{^n}
f/main()>U/io{print(small(1))}
```

`lyn --check` printed:

```text
proved small
check ok
```

A false `@pre`, `print(small(9))`, printed `failed small` and ended with 1.

A value that is not known, `n:=len("ab")` then `print(small(n))`, printed:

```text
checked at run time small
check ok
```

A written index inside the list, `print(get([4,5],1))`, printed:

```text
proved get
check ok
```

A written index outside it, `print(get([4,5],3))`, printed:

```text
lyn: E515: get: there is no element 3, the list has 2 (in fn ibad.main) at target/prove-doc/ibad.lyn:2
failed get
```

and ended with 1. `lyn prove` of that file printed `failed get` and ended with 1.

A local index that is known, `i:=9` and `print(get([1,2,3],i))`, printed `failed get` and ended with 1. An index that is not known, `i:=str_len(env_get("HOME"))`, printed:

```text
checked at run time get
check ok
```

A proved `@post`, `f/cap(n:I)>I@post{ret<=100}{^n}` called as `cap(7)`, printed:

```text
proved cap
check ok
```

`lyn prove` of a missing file printed `lyn: prove: target/prove-doc/no.lyn` and ended with 1.

On `main` `41dc531`, `lyn --check` of the proved `@pre` printed only `check ok`. `lyn prove` printed the usage and ended with 2.

Check time of that proved file, five alternating runs, median microseconds, process start included: `main` 3042, this tree 10119. `examples/hello.lyn`: `main` 3249, this tree 9129. The extra time is the prove run after the types.

`tests/dogfood/prove_contracts.lyn` covers the three results, a local value, `@post`, a missing file, and an unknown option.
