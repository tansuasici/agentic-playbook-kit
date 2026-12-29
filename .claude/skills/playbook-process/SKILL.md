---
name: playbook-process
description: Load the engineering playbook's process docs. Use when creating an issue, naming a branch, writing a commit, opening or reviewing a PR, setting up CI/CD, updating dependencies or handling a production incident.
---

# playbook-process

Read the playbook file that covers how this piece of work should flow, then follow it.

| Task | Read |
|------|------|
| Create or triage an issue | `process/issues.md`, then `templates/issue-feature.md` or `templates/issue-bug.md` |
| Move work across the board | `process/board-workflow.md` |
| Create or name a branch | `process/branching.md` |
| Write a commit message | `process/commits.md` |
| Open or merge a PR | `process/pull-requests.md`, then `templates/pull-request.md` |
| Review code | `process/code-review.md` |
| Set up or change CI/CD | `process/ci-cd.md` |
| Add, update or remove a dependency | `process/dependency-management.md` |
| Handle a production incident | `process/incident-response.md` |

## Where the files are

Use `playbook/` in the project when it exists: it is the team's own copy and may be edited. Otherwise read the same path under `${CLAUDE_PLUGIN_ROOT}/`.

Read only the rows that match the task. Where the project's AGENTS.md, CLAUDE.md or docs say something different, they win.
