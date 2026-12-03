# Contributing to Cornucopia

Thanks for helping out! This guide covers how changes get into Cornucopia.

## Workflow

`main` is protected. Nobody pushes to it directly, maintainers included. Every change goes through a branch and a pull request.

1. **Branch from an up-to-date `main`.** Name it `<type>/<short-description>`, using the same types as commits (below).
2. **Commit** in small, focused steps. Individual commit messages are free-form, because the PR is squashed.
3. **Open a pull request** against `main`. Use the template and fill in the testing section.
4. **CI must pass** (`ci-ok` and `pr-title`), and all review conversations must be resolved.
5. **Squash-merge.** The PR title becomes the commit on `main`, and the branch is deleted automatically.

```bash
git switch -c feat/my-change origin/main
git add -A && git commit -m "wip"
git push -u origin HEAD
gh pr create --title "feat(scope): add my change" --fill
gh pr merge --squash --auto --delete-branch   # merges itself once CI passes
```

## PR titles: Conventional Commits

PR titles are checked by CI:

```
<type>(<optional scope>): <description>
```

Types: `feat`, `fix`, `perf`, `docs`, `refactor`, `test`, `build`, `ci`, `chore`, `revert`. Add `!` after the type (`feat!: …`) or a `BREAKING CHANGE:` footer for breaking changes.

## Code of conduct

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

Contributions are licensed under the [Apache License 2.0](LICENSE).
