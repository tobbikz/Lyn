# Memory

Programs collect garbage in `src/host/x86_64/gc.S`. A collection runs after 4 MB, or when as much lives as that. [Build and debug](QA_DEBUG.md) has the longer note.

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

`LYN_MEM_LIMIT=BYTES` ends with `E508: out of memory` when the heap would grow past that size. A limit that tests can set is #779. Running generated code with a step limit, a memory limit and a time limit is #871. A program with a budget is #935. This page does not add another limit.

`lyn prof FILE` prints the bytes each function allocated. It does not print fuel used, and it does not print contracts that failed. The pasted run is in `docs/QA_DEBUG.md`.
