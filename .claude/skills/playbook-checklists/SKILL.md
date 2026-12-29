---
name: playbook-checklists
description: Run one of the engineering playbook's checklists. Use when starting a new project, onboarding to a project, checking a PR before merge, preparing a release or doing a security audit.
---

# playbook-checklists

Read the matching checklist and go through it item by item. Report each item as done, not done or not applicable, with what you checked; never tick one you didn't check.

| Task | Read |
|------|------|
| Start a new project | `checklists/new-project-setup.md`, with `templates/claude-md-starter.md` for its CLAUDE.md |
| Onboard to a project | `checklists/onboarding.md` |
| Check a PR before merge | `checklists/pre-merge.md` |
| Prepare a release | `checklists/release.md` |
| Audit security | `checklists/security-audit.md` |

## Where the files are

Use `playbook/` in the project when it exists: it is the team's own copy and may be edited. Otherwise read the same path under `${CLAUDE_PLUGIN_ROOT}/`.

Read only the rows that match the task. Where the project's AGENTS.md, CLAUDE.md or docs say something different, they win.
