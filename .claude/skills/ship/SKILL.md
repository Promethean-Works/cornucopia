---
name: ship
description: Takes a Cornucopia change from "code written" to an open PR with auto-merge: branch, local checks, commit, PR, handoff. Never waits for CI. Use whenever you are about to commit, push or open a pull request, or when finishing a task.
---

# Ship a Cornucopia change

Follow in order. Run what the diff needs, not everything.

## 1. Be on the right branch

```bash
git status -sb
```

Never work on `main` in the base checkout. If you are there: `git worktree add ../worktrees/cornucopia-<topic> -b <type>/<topic> origin/main` and continue in that folder. Types: `feat`, `fix`, `perf`, `docs`, `refactor`, `test`, `build`, `ci`, `chore`, `revert`. If you edited the base checkout by mistake: `git stash`, create the worktree, `git stash pop` there.

## 2. Local checks

```bash
flutter analyze --no-fatal-infos
flutter test
```

Done when both pass and you saw it. Also, depending on the diff:
- Drift table changed: `schemaVersion` bumped, migration added, `dart run build_runner build --delete-conflicting-outputs` run, generated files committed.
- UI changed: run the app or the golden tests and look; update goldens only for an intended change and review the images.
- Behaviour changed: update `docs/`.
- New dependency: say why in the PR; open-source licence only.

## 3. Review

For code diffs over about 100 lines, run the `review` skill (in a subagent if you can) before the PR. Give it the diff, not your conclusions. Fix what is real; note in the PR what you left and why.

## 4. Commit

Conventional Commit message, explain *why* in the body. Never commit to `main`, never force-push. Bring in `main` with `git merge origin/main`.

## 5. PR and auto-merge

```bash
git push -u origin HEAD
gh pr create --title "<type>(<scope>): <summary>" --body "<what, why, how verified, what wasn't>"
gh pr merge <n> --squash --auto --delete-branch
```

The title becomes the squash commit; CI checks it. State what you verified and what you did not. Then **stop: never wait for CI** (no `--watch`, polling or sleep loops). Report the PR as open with auto-merge on.

## 6. Later, when asked to check a PR

`gh pr checks <n>`. A failing check: read the log, fix on the PR branch, push. Never silence, skip or loosen a check to get green. Report pre-existing failures apart from new ones, and never claim a merge without checking it.
