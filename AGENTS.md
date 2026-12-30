# For agents and people who change Lyn

Read this first. Then [CONTRIBUTING.md](CONTRIBUTING.md) (the rules of the owner) and [docs/QA_DEBUG.md](docs/QA_DEBUG.md) (how to build,
test and debug). Every agent and every model works the same way, with the same bar: nobody gets a smaller one.

To write Lyn with fewer calls, use `lyn try`: the card of the language, many pieces in one call, `-s` to find a function and `-f FILE` to check a file ([docs/TRY.md](docs/TRY.md)).

## The steps of a change

1. **An issue first.** It has the form of [.github/ISSUE_TEMPLATE/issue.md](.github/ISSUE_TEMPLATE/issue.md): Problem, Reproduction,
   Actual, Expected, Proposal, Assembly, Acceptance criteria (a checklist), Out of scope, Depends on. An agent writes the issue and opens it only
   after a person says yes, unless the person asked for it.
2. **A branch from `main`, for one theme.** `git fetch origin && git switch -c fix/NAME origin/main`. One issue, or a few issues of one
   theme; never five things that do not go together. Never on top of another pull request. Never a commit on `main`.
3. **The bench before:** in a tree of `main`, `lyn bench --save --base /tmp/base.txt`.
4. **A test that fails before the change.** It goes in `tests/`, with `// expect:` lines (see docs/QA_DEBUG.md). Run it against `main`
   and keep what it printed: it has to fail there. One line at its top says what went wrong and which issue it is.
5. **The change.** Lyn first: write it in `.lyn`. Our own `.S` only when it is necessary, and only for the part that needs it. What can
   move from assembly to Lyn moves, and is removed from its `.S` file in the same change (rule 2, docs/ASSEMBLY.md). General, never for one product (rule 3).
   Probes, generators and scripts are `.lyn` too, also outside the repo: no `.py` and no `python3 -c` (rule 2).
6. **The docs, in the same commit.** After each pull request, and after each change inside that pull request, the existing `.md` pages
   the change touches are updated. Each example in them is run, and what it printed is pasted: numbers and line numbers come from the
   output, never from memory.
7. **The gates, all of them, every time:**
   - `lyn qa`: every test passes. A failure is followed to its cause and fixed, with its own test; never called "unrelated" without proof.
   - `lyn bench --compare --base /tmp/base.txt`: no program slower. If one is, say it, and why.
   - a change to the optimizer: `LYN_TRY=100000 LYN_SEED=5000 lyn tests/dogfood/two_paths.lyn` with 0 differences (rule 1).
   - a change to memory or the runtime: `LYN_GC_STRESS=1 lyn qa`. For one small program that has to collect on every allocation to its end: `LYN_GC_STRESS=all`.
   - work on a hot path that `tests/bench` does not run: a measure of its own, before and after, in turns.
8. **The commit.** The message says why. No name of an AI tool, no `Co-authored-by` of a tool, no "generated with": if the tool adds one,
   take it out before the push.
9. **`main` merged in** before the pull request is merged, and `lyn qa` again after it.
10. **The pull request**, with the sections of [.github/pull_request_template.md](.github/pull_request_template.md). Before it is
    opened, and again after each change to it:

    ```bash
    gh issue view 123 --repo tobbikz/Lyn --json body -q .body > 123.md
    lyn rigor pr.md 123.md          # one file for each issue it closes; it has to say PASS
    ```

11. **Merge, then close each issue** with one line: `Done in #PR, merged as SHA.` and what it does now.

## Words with one meaning here

- **Done**: every acceptance criterion met, each with its evidence. Not "most of them", not "the main ones".
- **Evidence**: the command that was run and what it printed, pasted. "Tested" without that is not evidence.
- **A criterion line**: the criterion of the issue copied word for word into the checklist, then `:` and its evidence:
  `- [x] A test reads a small YAML document: tests/dogfood/yaml_xml.lyn, passes; fails on main (no module)`.
  A criterion that is not met stays `- [ ]` and says why, and the report says it in its first sentence.
- **A limit**: something the change does not do. A limit found is work for the same change: it is broken (built, made exact, tested).
  It may stay only with `Blocked:` and a real reason: the owner has to say yes to a syntax change, the issue puts it out of scope, it
  needs hardware or a service that is not here, or another issue has to land first. "It is a lot of work" is not a reason.
- **Beyond**: a bug found on the way is fixed in the same change, with its test, and said as extra. The edge cases a reviewer would try
  (empty, wrong, very long, unicode, a second run) are tested without being asked.
- **Necessary assembly**: one of the three cases of rule 2 of CONTRIBUTING.md, said under `## Assembly` as `Necessary:` and the reason.
  A fix inside `gc.S`, `fe.S` or `jit.S` is one while that piece cannot move. A new command, tool or library is not.
- **A claim** ("faster", "the same", "fixed", "safe", "100%") comes with the command that shows it, or a line that begins with `Bar:` and
  names what was measured. What was not tried is said too.

## Labels

Each issue has one type, a priority when it is planned, and the areas it touches.

| Kind | Labels |
|---|---|
| type | `bug`, `feature`, `documentation`, `testing`, `performance`, `security`, `soundness` |
| priority | `p0` drop other work · `p1` checker and bugs that change data · `p2` missing language · `p3` TLS and PQC · `p4` commands, network, performance · `p5` Windows, macOS, GUI after the base |
| area | `language`, `runtime`, `tooling`, `library`, `platform`, `web`, `gui`, `packages`, `wire` |
| state | `parked`, `later`, `active`, `needs-human`, `epic`, `gap` |
| claims | `honesty`, `credibility`, `epistemic`, `policy` |
| program and domain | `epic`, `vision`, `adoption`, `domain`, `domains`, `quantum`, `biotech`, `medicine`, `climate`, `robotics`, `finance`, `law`, `dogfood`, `inspired`, `not-language` |
| rigor | `rigor: pendiente` (made before this standard: to be done again), `rigor: hecho` (done again with it) |

Each label says what it means in its description: `gh label list --repo tobbikz/Lyn`. `high` and `low` are the old priorities, kept
on the issues that have them; a new issue takes `p0` to `p5`. `enhancement` and `improvement` are now `feature`, `docs` is now
`documentation`, `test` is now `testing`. A pull request is opened only when `lyn rigor` passes, so a new one needs no rigor label.

## Reports

Short and selective, never short by leaving evidence out. In the language of the person who asked; what goes into the repository
(code, docs, commits, issues, pull requests) is in English. The shape:

```
Bar: the criteria of #N: met | not met (which)
Per criterion: [x] / [ ] and its evidence
Assembly: none | necessary, and why | moved to Lyn, what, and the assembly removed
Beyond: the extra fixes and edge cases, each with its test
Gates: qa N of N · bench · fails before / passes after
Limits: broken here, or Blocked: why not now
```
