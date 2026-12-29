# CLAUDE.md Starter Template

Copy this to the root of a new project and customize.

---

````markdown
# <Project Name> — CLAUDE.md

> <One-line description of the project>

---

## Development Process

Follow the playbook at https://github.com/tansuasici/agentic-playbook-kit
Before starting a task, read the files under `process/` and `conventions/` that match it, not all of them.

---

## Project Context

<!-- What is this project? Who uses it? What problem does it solve? -->

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Backend | |
| Frontend | |
| Database | |
| Cache | |
| CI/CD | |

---

## Getting Started

```bash
# Clone
git clone <repo-url>
cd <project>

# Install dependencies
<commands>

# Run locally
<commands>

# Run tests
<commands>
```

---

## Project Structure

```
<project>/
├── src/
│   └── ...
├── tests/
│   └── ...
└── ...
```

---

## Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `DATABASE_URL` | PostgreSQL connection string | Yes |
| `REDIS_URL` | Redis connection string | No (defaults to localhost) |

---

## Code Conventions

Follow `conventions/` in the agentic-playbook-kit. Project-specific overrides:

- <!-- Any project-specific rules that override or extend the playbook -->

---

## Task Management

<!-- Task tracker and its URL (GitHub Projects, Linear, Jira, a file in the repo...) -->
<!-- Kanban workflow: To Do → In Progress → Testing → Done -->

---

## Infrastructure

| Service | Port | Purpose |
|---------|------|---------|
| | | |

---

## Key Decisions

<!-- Link to ADRs or document project-specific architectural decisions here -->
````
