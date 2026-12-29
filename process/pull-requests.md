# Pull Request Process

## Core Rule

**Every change reaches `main` through a PR.** Even solo developers benefit from the audit trail, CI gate, and forced pause to review.

## PR Creation

### Title

- Keep under 70 characters
- Write it like a commit message: a type, then a lowercase description. `feat: add user auth`, `fix: resolve login loop`
- Use imperative mood: "add user auth" not "added user auth"

The squash merge turns the title into the commit message on `main`, so the [commit rules](commits.md#rules) apply to it.

### Body Structure

Every PR must have:

```markdown
## Summary
- <1-3 bullet points explaining what this PR does and why>

## Changes
- <List of significant changes, not a file-by-file diff>

## Test Plan
- [ ] Unit tests pass
- [ ] Manual testing done for <scenario>
- [ ] Edge cases considered: <list>

## Related
- Closes #<issue-number>
```

### Linking Issues

Always reference the issue:

- `Closes #42` — auto-closes the issue on merge
- `Fixes #42` — same behavior
- `Related to #42` — links without auto-closing (use for partial work)

## PR Rules

1. **One concern per PR** — Don't mix features, fixes, and refactors
2. **CI must pass** — Never merge with failing checks
3. **Keep PRs small** — Under 400 lines changed is ideal. Over 800 needs a good reason.
4. **No WIP merges** — If it's not ready, mark as Draft PR
5. **Self-review before requesting review** — Read your own diff first
6. **Update the branch** — Rebase or merge main before merging if behind

## Self-Review Checklist (Solo Developer)

Even without a team, review your own PR before merging:

- [ ] I've read every line of the diff
- [ ] No debug code, console.logs, or TODO comments left behind
- [ ] No hardcoded values that should be config
- [ ] Error handling is appropriate (not excessive, not missing)
- [ ] No security issues (SQL injection, XSS, exposed secrets)
- [ ] Tests cover the happy path and at least one edge case
- [ ] The PR does ONE thing (not bundled changes)

## Review Outcomes

| Outcome | Meaning | Next Step |
|---------|---------|-----------|
| **Approve** | Code is good to go | Merge the PR |
| **Comment / Request Changes** | Fixable issues found | Fix on the same branch, push, re-request review |
| **Decline** | Approach is fundamentally wrong | Close PR, new branch, new PR |

### Approve → Merge

Squash and merge (see [Merge Strategy](#merge-strategy)).

### Comment / Request Changes → Fix and Re-push

1. Read all review comments carefully
2. Fix the issues on the **same branch** (don't create a new one)
3. Commit the fixes with a descriptive message: `fix: address PR feedback — extract validation logic`
4. Push to the same branch — the PR updates automatically
5. Reply to each review comment explaining what you changed
6. Re-request review when all feedback is addressed

### Decline → New Approach

When the PR is declined, the approach itself is wrong — not just the details.

1. **Document why**: Add a comment on the declined PR explaining the reason
2. **Close the PR** (don't delete — keep it as history)
3. **Delete the old branch** (remote and local):

   ```bash
   git checkout main && git pull
   git branch -D feat/old-approach
   git push origin --delete feat/old-approach
   ```

4. **Create a new branch** with the revised approach:

   ```bash
   git checkout -b feat/new-approach
   ```

5. **Open a new PR** and reference the declined one:

   ```markdown
   ## Summary
   - Replaces #<declined-PR-number> with a different approach
   - Previous PR was declined because: <reason>

   ## Related
   - Closes #<original-issue>
   - Supersedes #<declined-PR-number>
   ```

6. The **original issue stays open** — only the PR was declined, not the work itself

### Key Point

> A declined PR is not a failure — it's the review process doing its job. The issue remains valid; only the implementation needs rethinking.

## Merge Strategy

**Squash and merge, always.** Each PR becomes one commit on `main`, which is easy to read and easy to revert. If a PR is too large to be one commit, split the PR.

After merge:

- Delete the feature branch (remote and local)
- Verify the issue was auto-closed
- Check that the board status updated

## What an AI Agent Asks First

An agent may create branches, commit, push its own branch and open PRs. It asks a person, and waits for a yes, before it:

1. Merges a PR
2. Pushes a tag or publishes a release
3. Deploys or rolls back
4. Deletes a remote branch

A yes covers that one action, not the next one. An agent never pushes to `main`.

## Draft PRs

Use Draft PRs when:

- Work is in progress but you want CI feedback
- You want to show the approach before finishing
- You need to save work across machines

Convert to "Ready for review" when done.

## PR Size Guide

| Size | Lines | Expectation |
|------|-------|-------------|
| Small | < 100 | Quick review, merge fast |
| Medium | 100-400 | Normal review cycle |
| Large | 400-800 | Needs justification. Consider splitting. |
| XL | 800+ | Almost always should be split. Exception: generated code, migrations. |
