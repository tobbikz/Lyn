# Contributions

**There is one way to run.** A function that cannot become machine code is an error with a number, not a slower way. A new piece of the language goes in `jit.S`.

| Do | Do not |
|---|---|
| Write it in `.lyn`. What needs a system call or speed goes in assembly | Link, load, vendor, or download the library of someone else |
| Ship each change with a test under `tests/` and a measure before and after | Bring back an interpreter to compare |
| Check what comes from outside before it gets to SQL, a command, or a path | Claim support without a test |
| After each pull request, and after each change inside that pull request, update the existing `.md` pages the change touches | Leave a page saying what the tree no longer does |

The rules of a change are in [CONTRIBUTING.md](../../CONTRIBUTING.md). The steps are in [AGENTS.md](../../AGENTS.md).
