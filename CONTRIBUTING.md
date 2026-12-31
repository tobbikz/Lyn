# How to work on Lyn

How to build, test, search and debug is in [docs/QA_DEBUG.md](docs/QA_DEBUG.md). The steps of a change, the words with one meaning and the
labels are in [AGENTS.md](AGENTS.md), for agents and people alike. Here are only the rules, that the owner has decided.

1. **Correct before fast.** A fast program that is wrong is wrong. The faults of the optimizer that were known are closed (#831); from now on an optimization enters
   only with an automatic comparison against the simple path, and with 0 differences:

   ```bash
   LYN_TRY=100000 LYN_SEED=5000 lyn tests/dogfood/two_paths.lyn    # programs at random, as always and with LYN_OPT=0
   ```

   If those programs do not have what the optimization changes, teach `two_paths.lyn` to write it, in the same change.
2. **Only `.lyn` and our own `.S`.** No other language, and no library of somebody else. `tests/dogfood/only_lyn.lyn` looks at it, and its lists only get shorter.

   **No `.py`, inside the repo or outside it.** The owner said it on 2026-12-30 (#1210). A probe, a generator, a measure or any other script made
   to work on Lyn is a `.lyn` file, also when it lives in `/tmp` and is thrown away: a probe called know is `know.lyn` and never a `.py` file. The same holds for `python3 -c`
   and for scripts of every other language. When Lyn lacks what the script needs, that gap is an issue. `lyn rigor` refuses a pull request that
   names such a script. The one exception is the rival of a comparison, the same program in another language that Lyn is measured against,
   and its line begins with `Rival:`.

   **Lyn first.** Every new fix and every new piece is written in `.lyn`. Assembly is written only when the change cannot be done without it,
   and then only the part that needs it (#1210). Assembly is necessary only when one of these holds:

   - the fault is inside code that is still assembly, and that piece cannot move to Lyn now;
   - it needs what Lyn cannot say today: exact registers, the stack, the start of the process, memory that must not allocate, or a system call
     or an instruction that no function of Lyn offers;
   - the same piece in Lyn was measured slower on a hot path, and the measure is pasted.

   "It is easier", "it is a primitive" and a guess about speed are no reasons. When the cause is something that Lyn lacks, name the issue for it.

   **What can move from assembly to Lyn moves.** The owner said yes to that on 2026-12-30 (#863). A piece can move when the one in Lyn runs beside
   the old one and gives the same results, `lyn qa` passes, `two_paths.lyn` finds 0 differences if the optimizer is touched, and neither
   `tests/bench` nor the piece itself gets slower. Until #1201 is fixed, look also at how each bench program ended and what it printed.
   A small piece that a fix touches moves in the same change. A larger one moves in a pull request of its own, in the order of #863.
   A piece that fails one of these stays in assembly, and the reason is written. Only the owner can accept a slower piece, in its issue.

   **What moves to Lyn is removed from assembly.** The change that makes the piece in Lyn the one that runs takes the old code out of its `.S`
   file, and removes the file when nothing is left in it. Both live together only while they are compared. [docs/ASSEMBLY.md](docs/ASSEMBLY.md)
   says for each `.S` file whether it moves or stays, and its row changes with the move.

   Each pull request says under `## Assembly` one of `None.`, `Necessary:` and why, or `Moved to Lyn:` and what moved, with `Removed:` and the
   assembly that went. The last two may go together.
3. **General, never for one product.** What is made with Lyn does not bend it. If a program needs something, ask what all programs need.

   **No product shortcuts** (#530). The engine of a product made with Lyn is written in `.lyn`, and not first in another language to be wrapped later. What is allowed
   is in [docs/agents/README.md](docs/agents/README.md#no-product-shortcuts).
4. **Each fix has a test that fails before it** and passes after it. It says in one line what went wrong and which issue it is.
5. **`lyn qa` before each commit.** There is no CI, and that is a decision: who makes the change runs the tests and says what came out.
6. **`tests/bench` before and after**, in the same computer and in turns, one and the other. No program may get slower. If one does, say it.
7. **One branch for each theme, from `main`.** No pull request on top of another one.
8. **A claim comes with the command that shows it.** "Faster", "the same", "fixed": with what was run and what it said. What was not tried is said too.
9. **A change of the syntax starts with a short design**, with examples. The owner says yes before there is code.
10. **One theme for each pull request.** One issue, or a few of the same theme. The pull requests that were open before this rule end
    as they are.
11. **Done is every acceptance criterion.** Each one is copied word for word into the checklist of the pull request, with its evidence.
    One that is not met stays `- [ ]`, says why, and is said first.
12. **A limit found is broken in the same change**, or it says `Blocked:` and the real reason (the owner's yes, out of scope, hardware,
    another issue first).
13. **The docs in the same commit**, with what the commands printed, pasted. After each pull request, and after each change inside that pull request, the existing `.md` pages the change touches are updated. A page that the change makes wrong is part of that change.
14. **No AI tool in the history.** No name of one, no `Co-authored-by` of one, in commits and pull requests.
15. **`main` merged in before the merge**, and `lyn qa` after it.
16. **`lyn rigor pr.md ISSUE.md...` says PASS** before the pull request is opened (the sections of
    [.github/pull_request_template.md](.github/pull_request_template.md)).
17. **The base comes first** (#565). The language, the checker, the machine code, the memory, the debugger and the tests are finished before any new domain is begun.
    The work of a new domain waits with the label `parked`: today #499 (chain and contracts) and #505 (JEPA). A percentage in a page comes with the
    command that proves it, or it is not written.
18. **A function exists only if it does what it says** (#891). A name without the thing behind it ends with `E330`. A safety function that does nothing is `p0`.
    `tests/dogfood/not_yet.lyn`, `no_constants.lyn` and `real_answers.lyn` look at it.

What can be used to attack somebody goes by [SECURITY.md](SECURITY.md).
