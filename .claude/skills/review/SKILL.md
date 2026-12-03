---
name: review
description: Reviews a Cornucopia diff for bugs and rule breaks (analyzer, tests, database migrations, offline-first, docs) without editing anything. Use before opening a PR or when asked to review a change or PR.
---

# Review a Cornucopia diff

Read-only: never edit. Get the diff with `git diff origin/main...HEAD` (or `gh pr diff <n>`). Read the surrounding code, not just the hunks, and `AGENTS.md` first.

Check, in this order:

1. **Correctness.** Logic errors, null and async mistakes (use of `BuildContext` after `await`, missing `mounted` checks, unawaited futures, disposed controllers or streams), wrong Riverpod usage (`ref.watch` in callbacks, `ref.read` in `build`), state that is lost on rebuild.
2. **Data safety.** A Drift table change without a `schemaVersion` bump and `onUpgrade` migration, or without regenerated `*.g.dart`; anything that could drop or rewrite users' existing data.
3. **Project rules from `AGENTS.md`.** Offline-first (no new network calls, accounts, keys or analytics), exact money and FIFO maths, iOS ML Kit bundle untouched.
4. **Tests.** A bug fix has a test that fails without it; no skipped or loosened tests; no analyzer ignores added to get green; golden updates are intended and the images look right.
5. **Dependencies.** Nothing added or upgraded as a side effect; licence is open source.
6. **Docs and PR hygiene.** `docs/` updated for behaviour changes; Conventional title; claims in the PR body match what was actually run.

Report findings ordered by severity, each as `file:line`, why it is wrong, and a suggested fix. Say plainly if you found nothing, and what you did not check. Don't pad with style nits.
