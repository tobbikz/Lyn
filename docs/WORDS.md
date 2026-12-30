# Words: a test from a rule said by a person (#973)

Who knows the rule of the business does not write tests. `lyn words FILE FUNCTION "SENTENCE"` turns the sentence into a Lyn test, and shows it
before anything is written:

```
$ lyn words clients.lyn tier "a client without deposits cannot be VIP"
the rule: a client without deposits cannot be VIP
  deposits of tier is "deposits"; tier=="VIP" is what it may not give
the test:
  | // words: a client without deposits cannot be VIP
  | // expect: ok
  | // limit: 20
  | // This test is the sentence above, for clients.tier: lyn words wrote it, and a person accepted it. Keep them together.
  | m/tier_words
  | i/clients
  | f/main()>U/io{
  |   bad:=0
  |   ?clients.tier("",[],0)=="VIP"{
  |     print("FAIL clients.tier(\"\",[],0) breaks: a client without deposits cannot be VIP")
  |     bad=1
  |   }
  |   ?clients.tier("a",[],1)=="VIP"{
  |     print("FAIL clients.tier(\"a\",[],1) breaks: a client without deposits cannot be VIP")
  |     bad=1
  |   }
  |   ?clients.tier("Ana Ruiz",[],1000)=="VIP"{
  |     print("FAIL clients.tier(\"Ana Ruiz\",[],1000) breaks: a client without deposits cannot be VIP")
  |     bad=1
  |   }
  |   ?bad==0{print("ok")}
  | }
the case that passes, with tier as it is: ok
the case that fails, with a tier that breaks the rule (it gives "VIP"): FAIL clients.tier("",[],0) breaks: a client without deposits cannot be VIP
nothing was written: --yes writes this test, with the sentence at its top
```

The case that passes is the test with the function as it is. The case that fails is the same test with a copy of the function that breaks the
rule. A test that does not fail then is not proposed. When the function as it is does not follow the sentence, it says so and ends with 1.

## The sentences

| Form | Example |
|---|---|
| a THING without PART cannot be RESULT | a client without deposits cannot be VIP |
| a THING with PART must be RESULT | an order with a discount must be approved |
| a THING with PART below / above N cannot be RESULT | a client with age below 18 cannot be VIP |

`must not be` and `is never` are `cannot be`. PART is a parameter of FUNCTION: its name, without case, `_` or a last `s`. RESULT is what
FUNCTION gives: a text written in it when it gives `S` (`"VIP"`), or its name when it gives `B` (`is_vip`). The other parameters take a few
values each: `0`, `1`, `1000`; `""`, `"a"`, `"Ana Ruiz"`; `[]`, `[5]`, `[1000,2000]`.

## A question, not a guess

A sentence that it does not understand gets a question, and it ends with 2:

```
question: which parameter of tier is "money"? It has name (S), deposits (L[I]), age (I)
question: which text of tier is "gold"? It gives "VIP", "basic", "new"
question: what has to be, and when? I do not understand "VIPs are rich". Say it as ...
```

It asks too when the function is not public, when a type has no examples, and when `below` speaks of a list.

## The sentence stays with its test

`--yes` writes the test beside FILE (`tier_words.lyn`, or OUT), with the sentence in its first line, `// words: ...`. `lyn words --list PATH...`
shows each test with its sentence. Under `tests/`, `lyn qa` runs it as any other test.

Test: `tests/cmd/words_one.lyn`.
