# Contributions

**There is one way to run.** A function that cannot become machine code is an error with a number, not a slower way. **Lyn first.** A new fix or a new piece goes in `.lyn`. Assembly, such as `jit.S`, is written only when the change cannot be done without it, and what can move from assembly to Lyn moves. Rule 2 of [CONTRIBUTING.md](../../CONTRIBUTING.md) says when.

| Do | Do not |
|---|---|
| Write it in `.lyn`. Only the part that cannot be done without assembly goes in `.S`, and the pull request says why | Link, load, vendor, or download the library of someone else |
| Move a piece of assembly to Lyn when it gives the same results and is not slower, and remove the old code ([ASSEMBLY.md](../ASSEMBLY.md)) | Write assembly because it is easier, or guess that Lyn would be slower |
| Write probes, generators and scripts in `.lyn`, also outside the repo | Use a `.py` file, `python3 -c` or a script of another language to work on Lyn |
| Ship each change with a test under `tests/` and a measure before and after | Bring back an interpreter to compare |
| Check what comes from outside before it gets to SQL, a command, or a path | Claim support without a test |
| After each pull request, and after each change inside that pull request, update the existing `.md` pages the change touches | Leave a page saying what the tree no longer does |

The rules of a change are in [CONTRIBUTING.md](../../CONTRIBUTING.md). The steps are in [AGENTS.md](../../AGENTS.md).
