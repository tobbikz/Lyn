---
name: Issue
about: Something that is wrong or missing in Lyn
---

## Problem
What is wrong or missing, and who it hurts.

## Reproduction
The smallest program or commands that show it, on `main` (say its commit).

## Actual
What they print now, pasted.

## Expected
What they should print.

## Proposal
How it could be fixed.

## Assembly
None, when the change is all in `.lyn`. Otherwise which part needs assembly and why, by rule 2 of CONTRIBUTING.md, and what can move from assembly to Lyn and so leaves its `.S` file (docs/ASSEMBLY.md).

## Acceptance criteria
- [ ] Each one can be checked by a test or a command. A pull request copies each line word for word into its checklist.
- [ ] `tests/bench` is not slower.

## Out of scope
What this issue does not ask for.

## Depends on
Other issues that have to land first, or nothing.
