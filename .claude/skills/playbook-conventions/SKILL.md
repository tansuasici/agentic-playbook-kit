---
name: playbook-conventions
description: Load the engineering playbook's coding conventions. Use when writing or changing code and the task touches naming, REST APIs, error handling, tests, logging, monitoring, performance, accessibility, i18n, Docker, git hooks, environments, documentation, .NET, Next.js or Python.
---

# playbook-conventions

Read the playbook files for the stack and the concern at hand, then write the code to match.

| Task | Read |
|------|------|
| Name things, in any language | `conventions/naming.md` |
| Write .NET / C# | `conventions/dotnet.md` |
| Write Next.js / React | `conventions/nextjs.md` |
| Write Python | `conventions/python.md` |
| Design a REST API | `conventions/api-design.md` |
| Return API errors | `conventions/api-error-format.md` |
| Handle exceptions | `conventions/error-handling.md` |
| Write tests | `conventions/testing.md` |
| Add logging | `conventions/logging.md` |
| Add metrics, tracing, alerts or health checks | `conventions/observability.md` |
| Work on performance or caching | `conventions/performance.md` |
| Write a Dockerfile or Compose file | `conventions/docker.md` |
| Set up git hooks | `conventions/git-hooks.md` |
| Manage environments, flags or secrets | `conventions/environment-management.md` |
| Write a README, API docs or comments | `conventions/documentation.md` |
| Build accessible UI | `conventions/accessibility.md` |
| Translate or localize | `conventions/i18n.md` |

## Where the files are

Use `playbook/` in the project when it exists: it is the team's own copy and may be edited. Otherwise read the same path under `${CLAUDE_PLUGIN_ROOT}/`.

Read only the rows that match the task. Where the project's AGENTS.md, CLAUDE.md or docs say something different, they win.
