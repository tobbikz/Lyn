# Property tests (#700)

`lyn prop [--seed N] FILE` runs FILE with `LYN_SEED`. `std/prop.lyn` draws values from that seed. A failure shrinks to a smaller input and prints the command that repeats it.

A property that holds, from seed 1:

```text
property passed
```

`lyn prop --seed 1` of a property that fails when the number is 3 or more printed:

```text
fail 271
shrink 3
replay lyn prop --seed 1 /tmp/lync/old/s1106/bad.lyn --at 3
```

The same seed printed the same three lines again. Running that printed command printed them again. `tests/cmd/prop.lyn` covers pass, fail, shrink and replay.
