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
3. **General, never for one product.** What is made with Lyn does not bend it. If a program needs something, ask what all programs need.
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

What can be used to attack somebody goes by [SECURITY.md](SECURITY.md).
