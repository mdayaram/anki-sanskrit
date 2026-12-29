# Branch and pull request policy

This policy applies to every Replit agent and every repository change.

## Before editing

- Check the current branch and working-tree status before making changes.
- Never edit, commit, or push changes on `main`. If the workspace starts on `main`, create or switch to a feature branch before editing.
- Preserve any pre-existing changes. Do not discard, reset, overwrite, or include changes you did not make in your commit. If you cannot safely move to a feature branch without disturbing existing work, stop and report the blocker.

## Commit and handoff

- Commit changes only on the feature branch, push only that branch, and open a pull request targeting `main` for the repository owner to review.
- Do not merge the pull request. The owner merges it manually.
- If you cannot safely use a non-`main` branch, push the feature branch, or create and verify the pull request, stop and report the blocker. Never fall back to committing or pushing to `main`.
