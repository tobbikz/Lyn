# Exact decimals for money (#813)

`std/dec.lyn` keeps a decimal as a text. `dec.sum`, `dec.sub`, `dec.mul` and `dec.cmp` do not use Float. A text that is not a decimal gives `""`.

```lyn
m/money
i/dec
f/main()>U/io{
  print(dec.sum("0.1","0.2"))
  print(dec.sum("10.00","0.25"))
  print(dec.sum("1.30","-2.50"))
}
```

```text
0.3
10.25
-1.20
```

`tests/language/money.lyn` also printed `0.99`, `5.00` and `1000000000000000000.00`.
