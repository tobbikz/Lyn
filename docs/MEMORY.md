# Memory

Programs collect garbage in `src/host/x86_64/gc.S`. A collection runs after 256 KB to 4 MB, or when as much lives as that. It begins with 256 KB, and doubles while collecting takes more than 1 part in 128 of the time: a program that makes a lot gets to 4 MB at once, and one that waits stays small. [Build and debug](QA_DEBUG.md) has the longer note.

```mermaid
flowchart LR
  Alloc[a value is made] --> Live{a name still holds it?}
  Live -->|yes| Keep[it stays]
  Live -->|no| Free[the collector frees it]
  Free --> Limit["LYN_MEM_LIMIT"]
  Limit -->|past the size| Err[E508]
```

A cycle frees what nothing holds. A value that a name still holds stays.

The command below is a loop that builds a list of 8,000 texts, 200 times, and drops the list each time. Measured with `lyn prof` on the binary built from this tree:

```text
200
  time    54.30 ms wall   51.56 ms cpu in program   1.01 ms cpu in system   (97% cpu)
  memory  20.8 MB now   20.7 MB peak
  values  244.44 MB allocated   0.44 MB live at last collection   60 collections, 3.05 ms
```

The loop allocated 244.44 MB and the peak stayed at 20.7 MB, with 60 collections. The times are of that one run. A later run can print other milliseconds. The peak is the fact this page keeps: the loop did not grow without bound.

The heap has 8 GB at most. What does not fit ends the program with `E508: out of memory` and its line: a text, a list, a map, what `str_replace`, `str_join`, `str_split` and `read_file` give (`tests/dogfood/heap_far.lyn`). When the computer has less than that, it is the system that ends the program.

`LYN_MEM_LIMIT=BYTES` ends with `E508: out of memory` when the heap would grow past that size. A limit that tests can set is #779. `lyn guest` runs generated code with it, and with a limit of steps and of time ([Guest](GUEST.md), #871). A program with a budget is #935. This page does not add another limit.

`lyn prof FILE` prints the bytes each function allocated. It does not print fuel used, and it does not print contracts that failed. The pasted run is in `docs/QA_DEBUG.md`.

## A program that waits

What a program needed once stays with it, as it may need it again. `mem_rest()` is for one that did a lot and now waits: it collects, and gives back to the system the blocks of the heap where nothing lives, the free memory of `malloc`, the stacks where no task is, and the pages of its own file, that come back from it when they are read. It gives how many bytes of the heap that is.

```lyn
m/rested
f/main()>U/io{
  xs:=list_map(range(0,200000),|i|[i,i+1])
  print(len(xs))
  xs=[]
  print(mem_rest()>1000000)
}
```
```text
200000
true
```

It costs one collection and then a page fault for each 4 KB that is needed again, so it is not for the middle of the work. `std/serve.lyn` calls it after a second in which nothing came ([SERVE.md](SERVE.md#many-connections)).

In a program of `--aot`, or a command of `lyn`, the collector does not read the program itself: the system says which of its pages were written (`/proc/self/pagemap`), and only those are looked at.

## Stress

`LYN_GC_STRESS` makes the collector run often and fills freed cells with `0xDB`, so that a value freed too early shows.

| Value | When it collects |
|---|---|
| `1` | On every allocation until the collections of the process have taken 20 ms. After that they are spaced so that they take about half as long as the rest of the program |
| `all` | On every allocation, to the end. For one small program: a long one can take many minutes |
| `N`, more than 1 | Every `N` allocations |
| `0`, empty, or another word | As without it |

```mermaid
flowchart LR
  Alloc[an allocation] --> Spent{less than 20 ms spent collecting?}
  Spent -->|yes| Each[collect now]
  Spent -->|no| Gap[wait some allocations, then collect]
  Gap --> Pace[the wait follows what the collections cost]
```

With `1`, at most 2048 ns are counted for each allocation, so time spent waiting for another program buys no more collections. The wait varies by up to a quarter, so that a loop is not always met at the same place. The usual collection still happens. The price is that in a long program most allocations are not followed by a collection, and two runs do not collect at the same places.

Before #1200, `1` was what `all` is now. On `main` `9357bfb`, `LYN_GC_STRESS=1 lyn qa` printed `qa: 311 passed, 26 failed (337 runs) in 1152808 ms, 24 jobs`. With the spacing it printed:

```text
qa: 338 passed, 0 failed (338 runs) in 29970 ms, 24 jobs
```

`tests/dogfood/gc_stress_pace.lyn` looks at each value and printed `gc stress pace: 0 wrong`. `tests/dogfood/length_cache.lyn` compares times of about 1 ms, less than one collection, so under stress it takes those times in a process without it. When one measure comes out too long, it measures up to five more times and keeps the best.
