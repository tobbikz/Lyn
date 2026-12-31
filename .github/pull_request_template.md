## Summary

What was wrong, in one or two sentences. Then, for each issue, its acceptance criteria copied word for word, each with its evidence:

- [x] CRITERION OF THE ISSUE, WORD FOR WORD: the test that shows it, passes here; fails on main (what it printed there)
- [ ] A CRITERION NOT MET: why, and where it goes (see Limits)

Beyond: the bugs found on the way and the edge cases tested, each with its test.

## Measured

| test | on main | here |
|---|---|---|
| tests/... | fails: what it printed | passes |

- `lyn qa`: N of N.
- `lyn bench --compare`: what it said for each program that changed.
- other gates that apply: two_paths, `LYN_GC_STRESS=1 lyn qa`, a measure of a hot path.
- Probes, generators and scripts used for this change are `.lyn`, also outside the repo. A rival of a comparison goes on a line that begins with `Rival:`.

## Assembly

- None.
- Necessary: WHICH FILE, AND WHY IT CANNOT BE IN LYN (rule 2 of CONTRIBUTING.md)
- Moved to Lyn: WHICH PIECE MOVED, AND WHERE IT IS NOW. Removed: WHICH ASSEMBLY WENT

## Merge with main

The commit of `main` merged in, and `lyn qa` after it.

## Limits

- What it does not do. Blocked: why it cannot be done now (owner's yes to a syntax change, out of scope in the issue, hardware, another issue).

## Issues

#N is closed by this pull request.

## Test plan

The commands to run it again: `lyn qa`, `lyn tests/...`, `lyn rigor pr.md N.md`.
