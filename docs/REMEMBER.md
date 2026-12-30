# Memory of an agent, with its mark (#1061)

`std/memory.lyn` keeps what an agent remembers with where it came from and its mark, and a day when it expires. `lyn memory`
lists it and erases it. The page is REMEMBER.md because MEMORY.md is the collector.

```
m/agent
i/memory
f/main()>U/io,fs{
  s:="/tmp/agent.memory"
  r:=memory.keep(s,"city",infer("Lima"),"Inferred","source:web",0)
  print(ok(r))
  r=memory.keep(s,"zip","15001","Verified","source:registry",30)
  print(ok(r))
  r=memory.keep(s,"route","Lima-15001","Verified","key:city,key:zip",0)
  print(ok(r))
  #memory.recall(s,"city"){Some(v)>{print(v)} None>{print("none")}}
}
f/ok(r:Result[S,S])>S{
  #r{Ok(m)>{^m} Err(e)>{^e}}
}
```

The run printed:

```
Inferred
Verified
Inferred
Lima
```

```
$ lyn memory list /tmp/agent.memory
city: Inferred from source:web, kept 0 days ago, does not expire
zip: Verified from source:registry, kept 0 days ago, expires in 30 days
route: Inferred from key:city,key:zip, kept 0 days ago, does not expire
$ lyn memory erase /tmp/agent.memory registry
erased 2 that came from registry: zip, route
```

## Inferred never comes back as Verified

- `keep` takes the mark (`Verified`, `Inferred` or `Tainted`) and where it came from: `source:NAME`, or the keys it was made from
  (`key:city,key:zip`). What is made from an Inferred or Tainted thing is kept with that mark, whatever is asked: `route` above.
- `recall` reads the value from a file, so the language marks it `Tn` (docs/MARKS.md); what was kept Inferred comes back through
  `infer`, `Inf` too. So nothing that comes back is Verified, not even what was kept as Verified: where a Verified value is wanted (a
  path, SQL, a command, an address), `lyn --check` says E340 until a verifier of the program looks at it again.
- Changing the mark in the file does not change that. `tests/cmd/memory_one.lyn` writes `Verified` over `Inferred` in the store and
  `lyn --check` still says E340.
- An expired thing does not come back (`None`), and `list` says `expired: it does not come back`. `lyn memory expired STORE` erases them.
  `$LYN_MEMORY_NOW` (ms) is a clock for tests.

## One command erases all that came from one source

`lyn memory erase STORE SOURCE` erases what came from `source:SOURCE`, and what was made from it (`key:..`), and what was made
from that, until nothing else came from it. It says each key that went. `memory.erase_source(store,name)` does the same in a program.

## The store

A file with one line for each thing: `key`, `mark`, `from`, `kept`, `expires` (ms since 1970; 0 does not expire) and the value, with
`\\`, `\n` and `\t` written so. A write goes to a neighbour file and then takes its place. A store whose lines are not whole is
damaged: `lyn memory list` says so and ends with 1, and `recall` gives `None`. Another program that writes a whole store can write
anything in it, and what it writes still comes back as `Tn`.

Test: `tests/cmd/memory_one.lyn`.
