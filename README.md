<p align="center">
  <img src="https://agenticplaybookkit.tansuasici.com/assets/logo.png" alt="Agentic Playbook Kit" width="160">
</p>

<h1 align="center">Agentic Playbook Kit</h1>

<p align="center">Your team's engineering rules as files an AI coding agent reads before it starts work: branching, commits, PRs, conventions, architecture and checklists.</p>

<p align="center">
  <b><a href="https://agenticplaybookkit.tansuasici.com">Documentation</a></b> ·
  <a href="https://github.com/tansuasici/agentic-playbook-kit/releases">Releases</a>
</p>

[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/tansuasici/agentic-playbook-kit/blob/main/LICENSE)
[![Markdown Lint](https://github.com/tansuasici/agentic-playbook-kit/actions/workflows/lint.yml/badge.svg)](https://github.com/tansuasici/agentic-playbook-kit/actions/workflows/lint.yml)
[![Version](https://img.shields.io/github/v/release/tansuasici/agentic-playbook-kit?color=green&label=version)](https://github.com/tansuasici/agentic-playbook-kit/releases/latest)

Part of the Agentic kit family ([Code](https://github.com/tansuasici/agentic-code-kit), [Research](https://github.com/tansuasici/agentic-research-kit), [Design](https://github.com/tansuasici/agentic-design-kit), [Marketing](https://github.com/tansuasici/agentic-marketing-kit), [Video](https://github.com/tansuasici/agentic-video-kit)). Agentic Playbook Kit writes down how software gets built — from branching strategy to code conventions — so your agent and your teammates follow the same rules.

**Purpose**: Every new project reads this repo first and follows these standards. No reinventing the wheel.

## Table of Contents

- [Install](#install)
- [How to Use](#how-to-use)
- [Structure](#structure)
- [Quick Reference](#quick-reference)
- [Principles](#principles)
- [Contributing](#contributing)
- [License](#license)

## Install

The default install is for Claude Code. For other agents, add [`--skills-only`](#other-agents).

From your project folder:

```bash
npx @tansuasici/agentic-playbook-kit init
```

This adds three things and touches nothing else:

- `playbook/`: the docs in this repo (process, conventions, architecture, templates, checklists)
- `.claude/skills/playbook-*/`: four skills that tell your agent which doc to read for the task
- `.claude/rules/playbook.md`: a short pointer to the playbook, loaded every session

Your `CLAUDE.md` is never changed, and files you already have are kept. Edit the files in `playbook/` to match your team: upgrades and uninstall leave edited files alone.

### From a clone

```bash
git clone https://github.com/tansuasici/agentic-playbook-kit ~/agentic-playbook-kit
bash ~/agentic-playbook-kit/install.sh "$PWD"
```

### As a Claude Code plugin

Inside Claude Code:

```text
/plugin marketplace add tansuasici/agentic-plugins
/plugin install playbook-kit@tansuasici
```

The plugin brings the four skills and the docs they read, and adds nothing to your repo. Your agent loads a skill when the task matches it. To have the pointer in every session, or your own edited copy of the docs, use npx or the clone. If a project has a `playbook/` folder, the plugin's skills read that copy first.

### Skills

| Skill | Loads the docs for |
|-------|--------------------|
| `playbook-process` | Issues, branches, commits, PRs, reviews, CI/CD, dependencies, incidents |
| `playbook-conventions` | Naming, APIs, errors, tests, logging and the stack guides |
| `playbook-architecture` | ADRs, database, security, multi-tenancy |
| `playbook-checklists` | New project, onboarding, pre-merge, release, security audit |

Run one yourself with `/playbook-process`, or `/playbook-kit:playbook-process` from the plugin.

### Other agents

For agents that read `.agents/skills/` instead of `.claude/`:

```bash
npx @tansuasici/agentic-playbook-kit init --skills-only
```

This writes `playbook/`, `.agents/skills/playbook-*/` and `.agents/kits/playbook-kit/VERSION` (the installed version number), and nothing else: not `.claude/`, `AGENTS.md`, `CLAUDE.md` or `GEMINI.md`. The skills are the same four, with every path under `playbook/`. If a skill folder of the same name already exists and isn't this kit's, the installer leaves it alone and warns you.

### Options

| Command | Description |
|---------|-------------|
| `init --skills-only` | Install `playbook/` and `.agents/` only; works with the flags below |
| `init --upgrade` | Update the files you haven't edited, in whichever set you installed |
| `init --force` | Replace every kit file, including ones you edited |
| `init --gitignore` | Keep the kit out of your repo |
| `init --dry-run` | Print what would happen; change nothing |
| `uninstall` | Ask first, then remove what the kit installed; edited files stay |
| `uninstall --skills-only` | Remove only a `--skills-only` install; a `.claude/` install and its `playbook/` stay |
| `uninstall --keep-project` | Remove the skills and the pointer; keep all of `playbook/` |
| `skills` | List the skills |

Requirements: bash (Node 18+ for npx).

### Next to another Agentic kit

The other kits in the family each own `CLAUDE.md` and a set of hooks, so only one of them fits in a folder. This kit uses neither, so it installs next to any of them.

## How to Use

### For AI coding agents

After an install there is nothing to set up. To follow the playbook without installing it, add this to your project's `CLAUDE.md`:

```markdown
## Development Process
Follow the playbook at https://github.com/tansuasici/agentic-playbook-kit
Before starting a task, read the files under process/ and conventions/ that match it, not all of them.
Apply templates/ when creating issues and PRs.
```

Or at the start of a session:

> "Read the agentic-playbook-kit repo first, then work on this project."

### For Yourself

Bookmark this repo. Before starting a new project, run through `checklists/new-project-setup.md`.

---

## Structure

```text
agentic-playbook-kit/
  process/                     How work flows
    branching.md               Branch strategy and naming
    commits.md                 Conventional Commits rules
    issues.md                  Issue creation and lifecycle
    pull-requests.md           PR process and review outcomes
    board-workflow.md          Kanban board flow
    ci-cd.md                   CI/CD pipeline standards
    code-review.md             How to review code
    incident-response.md       What to do when production breaks
    dependency-management.md   Adding, updating, removing deps
  conventions/                 How code is written
    dotnet.md                  .NET / C# standards
    nextjs.md                  Next.js / React standards
    python.md                  Python standards
    naming.md                  Naming conventions (all languages)
    api-design.md              REST API design standards
    api-error-format.md        Standard error response format (RFC 7807)
    error-handling.md          Exception handling patterns
    testing.md                 Testing philosophy and practices
    logging.md                 Logging levels, structured logging
    observability.md           Metrics, tracing, alerting, health checks
    performance.md             Response budgets, caching, N+1 prevention
    docker.md                  Dockerfile and Compose best practices
    git-hooks.md               Pre-commit hooks setup
    environment-management.md  Environment config, feature flags, secrets
    documentation.md           README template, API docs, inline comments
    accessibility.md           WCAG 2.1 AA, keyboard nav, screen readers
    i18n.md                    Internationalization and localization
  architecture/                How systems are designed
    decisions.md               Architecture Decision Records (ADR)
    multi-tenancy.md           Multi-tenancy with RLS
    security.md                Security standards and OWASP
    database.md                Schema design, migrations, indexing
  templates/                   Copy-paste templates
    issue-feature.md           Feature request template
    issue-bug.md               Bug report template
    pull-request.md            PR template
    claude-md-starter.md       CLAUDE.md starter for new projects
  checklists/                  Step-by-step checklists
    new-project-setup.md       New project bootstrap
    pre-merge.md               Pre-merge review
    release.md                 Release process
    security-audit.md          Periodic security audit
    onboarding.md              New developer onboarding
  .github/                     GitHub integration
    ISSUE_TEMPLATE/            Native issue templates (bug, feature)
    PULL_REQUEST_TEMPLATE.md   Native PR template
    workflows/lint.yml         Markdown lint + broken link check
  .claude/skills/              Skills that load the right doc for the task
  .claude-plugin/              Claude Code plugin manifest
  rules/playbook.md            The pointer npx installs as .claude/rules/playbook.md
  bin/                         npx entry point
  install.sh                   Copies the kit into a project
  uninstall.sh                 Removes it again
  labels.yml                   Standard GitHub label set
  CONTRIBUTING.md              How to contribute
  CODE_OF_CONDUCT.md           Community standards
  CHANGELOG.md                 Version history
  VERSION                      Current version (semver)
  LICENSE                      MIT License
```

## Quick Reference

| I want to... | Read this |
|--------------|-----------|
| Start a new project | [checklists/new-project-setup.md](checklists/new-project-setup.md) |
| Onboard to a project | [checklists/onboarding.md](checklists/onboarding.md) |
| Create a feature branch | [process/branching.md](process/branching.md) |
| Write a commit message | [process/commits.md](process/commits.md) |
| Open an issue | [process/issues.md](process/issues.md) + [templates/](https://github.com/tansuasici/agentic-playbook-kit/tree/main/templates) |
| Open a PR | [process/pull-requests.md](process/pull-requests.md) |
| Review code | [process/code-review.md](process/code-review.md) |
| Set up CI/CD | [process/ci-cd.md](process/ci-cd.md) |
| Handle a production incident | [process/incident-response.md](process/incident-response.md) |
| Manage dependencies | [process/dependency-management.md](process/dependency-management.md) |
| Design a REST API | [conventions/api-design.md](conventions/api-design.md) |
| Handle API errors | [conventions/api-error-format.md](conventions/api-error-format.md) |
| Handle exceptions | [conventions/error-handling.md](conventions/error-handling.md) |
| Write .NET code | [conventions/dotnet.md](conventions/dotnet.md) |
| Write Next.js code | [conventions/nextjs.md](conventions/nextjs.md) |
| Write Python code | [conventions/python.md](conventions/python.md) |
| Write tests | [conventions/testing.md](conventions/testing.md) |
| Set up logging | [conventions/logging.md](conventions/logging.md) |
| Set up monitoring | [conventions/observability.md](conventions/observability.md) |
| Optimize performance | [conventions/performance.md](conventions/performance.md) |
| Write a Dockerfile | [conventions/docker.md](conventions/docker.md) |
| Set up git hooks | [conventions/git-hooks.md](conventions/git-hooks.md) |
| Manage environments | [conventions/environment-management.md](conventions/environment-management.md) |
| Write documentation | [conventions/documentation.md](conventions/documentation.md) |
| Make it accessible | [conventions/accessibility.md](conventions/accessibility.md) |
| Add i18n support | [conventions/i18n.md](conventions/i18n.md) |
| Design a database | [architecture/database.md](architecture/database.md) |
| Design a multi-tenant system | [architecture/multi-tenancy.md](architecture/multi-tenancy.md) |
| Review before merge | [checklists/pre-merge.md](checklists/pre-merge.md) |
| Prepare a release | [checklists/release.md](checklists/release.md) |
| Run a security audit | [checklists/security-audit.md](checklists/security-audit.md) |

## Principles

1. **Every change has an issue** — No ad-hoc work. Track everything.
2. **Every issue has a branch** — Never push directly to main.
3. **Every branch has a PR** — Even solo. PRs are your audit trail.
4. **CI must pass before merge** — No exceptions. Tests are not optional.
5. **Keep commits atomic** — One concern per commit. Easy to bisect, easy to revert.
6. **Simplicity over cleverness** — Make it work, make it right, then make it fast.

## Contributing

Contributions are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

This project is licensed under the [MIT License](https://github.com/tansuasici/agentic-playbook-kit/blob/main/LICENSE).
