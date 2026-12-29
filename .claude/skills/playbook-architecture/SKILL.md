---
name: playbook-architecture
description: Load the engineering playbook's architecture docs. Use when recording an architecture decision (ADR), designing a database schema or migration, adding authentication or other security-sensitive code, or building multi-tenancy.
---

# playbook-architecture

Read the playbook file for the design question at hand before proposing a design.

| Task | Read |
|------|------|
| Record or look up a decision | `architecture/decisions.md` |
| Design a schema, migration or index | `architecture/database.md` |
| Work on auth, secrets or input handling | `architecture/security.md` |
| Isolate tenants' data | `architecture/multi-tenancy.md` |

## Where the files are

Use `playbook/` in the project when it exists: it is the team's own copy and may be edited. Otherwise read the same path under `${CLAUDE_PLUGIN_ROOT}/`.

Read only the rows that match the task. Where the project's AGENTS.md, CLAUDE.md or docs say something different, they win.
