# Sabotage: the same tests, when the computer fails (#941)

Programs are tested when everything works. `lyn qa --sabotage SEED` runs them again with one failure each, that the seed chooses:

| Failure | What fails | What the program sees |
|---|---|---|
| read | the Kth `read_file` or `list_dir` | `lyn: E_FS: open PATH (sabotage: the file cannot be read)`, exit 1 |
| write | the Kth `write_file` | `lyn: E_FS: write PATH (sabotage: no room left on the disk)`, exit 1; nothing is written |
| network | the Kth `http_get` or `net.dial` | `http_get` ends with `sabotage: the network is cut`; `net.dial` gives `Err` with that text; nothing is asked and nothing is dialled |
| time | `now_ms` from the Kth call on | the clock one hour later, or one hour before |
| memory | the heap | `lyn: E508: out of memory` when it would grow past 1, 2, 4 or 8 MiB (`LYN_MEM_LIMIT`) |

```bash
lyn qa --sabotage 3 tests/cmd          # the same as lyn sabotage 3 tests/cmd
lyn sabotage 3 -k files -t 20 progs    # only paths with "files" in them, 20 seconds a run
```

```
seed 3
/tmp/lyn_sabotage_one_1000/progs/big.lyn: memory: the heap cannot grow past 4 MiB: broke: exit 1: lyn: E508: out of memory (in fn big.main) at /tmp/lyn_sabotage_one_1000/progs/big.lyn:5
/tmp/lyn_sabotage_one_1000/progs/clock.lyn: time 2 of 2: the clock jumps one hour back, at main:7 (now_ms): broke: exit 0: time went back
/tmp/lyn_sabotage_one_1000/progs/files.lyn: write 2 of 2: the disk is full, at main:7 (/tmp/sabt_files_1000/two.txt): broke: exit 1: lyn: E_FS: write /tmp/sabt_files_1000/two.txt (sabotage: no room left on the disk)
/tmp/lyn_sabotage_one_1000/progs/net.lyn: network 1 of 1: the network is cut, at main:3 (http://127.0.0.1:1/): broke: exit 1: lyn: E_NET: http_get: http://127.0.0.1:1/ (sabotage: the network is cut)
seed 3: 4 programs, 4 broke, 0 held, 0 could not be watched
simulated: no disk was filled, no network was cut, the clock of the computer was not changed
```

That is `lyn qa --sabotage 3 progs` in the folder of `tests/cmd/sabotage_one.lyn`: the paths are whole. It ends with 1 when a program broke. Each line says the failure, which call of how many, the function and the line, what that call was given, and
what the program said.

## How

For each program:

1. It runs as it is.
2. A copy runs, where each `read_file(..)`, `list_dir(..)`, `write_file(..)`, `http_get(..)`, `now_ms()` and `net.dial(..)` of the program, of the modules
   beside it, and of the std modules it takes, is `sabotage.s_read_file("main:14",..)` and so on (`std/sabotage.lyn`, made by `source.swap`, `docs/SOURCE.md`). The rewritten std modules sit beside the copy, and `i/` finds them before `std/`. Without a plan
   each one is the real call; it only counts them. When the copy does not give what the program gives, the line says so: "could not be watched".
3. The seed and the name of the file choose the failure, among the kinds that the copy did use, and which call: the same seed gives the
   same failures. Memory can always be chosen.
4. The copy runs with that failure. "held": the output and the exit are the same. "broke": they are not.
5. The program runs again as it is. When it does not give what it gave first, the line ends with "the failure left something behind": a
   folder half made, a file half written.

The failures are simulated: the call that fails does not do what it says, and the others are the calls that the program makes anyway. No disk is
filled, no network is cut, the clock of the computer is not changed, and the memory limit is only of the heap of that process
(`LYN_MEM_LIMIT=BYTES`, in `src/host/x86_64/gc.S`: one comparison when the heap takes a new block of 64 KiB).

## What it does not see

- A call that the program makes from a text, `proc.run`, is another process: it gets `LYN_MEM_LIMIT`, and no other failure.
- A program whose output changes from run to run cannot be judged: "could not be watched".
- One failure per program and seed. Another seed gives other failures.

Test: `tests/cmd/sabotage_one.lyn`.
