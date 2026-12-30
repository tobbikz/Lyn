# Memory

Programs collect garbage in `src/host/x86_64/gc.S`. `docs/QA_DEBUG.md` says a collection runs after 4 MB, or when as much lives as that.

A cycle frees what nothing holds. A value that a name still holds stays.

The command below is a loop that builds a list of 8,000 texts, 200 times, and drops the list each time. Measured with `lyn prof` on the binary of `main` 5ea408a:

```text
200
  time    60.31 ms wall   54.12 ms cpu in program   2.00 ms cpu in system   (93% cpu)
  memory  20.8 MB now   20.7 MB peak
  values  244.44 MB allocated   0.44 MB live at last collection   60 collections, 3.65 ms
```

The loop allocated 244.44 MB and the peak stayed at 20.7 MB, with 60 collections. The times are of that one run. A later run can print other milliseconds. The peak is the fact this page keeps: the loop did not grow without bound.

`LYN_MEM_LIMIT=BYTES` ends with `E508: out of memory` when the heap would grow past that size. A limit that tests can set is #779. Running generated code with a step limit, a memory limit and a time limit is #871. A program with a budget is #935. This page does not add another limit.

`lyn prof FILE` prints the bytes each function allocated. It does not print fuel used, and it does not print contracts that failed. The pasted run is in `docs/QA_DEBUG.md`.
