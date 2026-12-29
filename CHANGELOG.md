# Changelog

All notable changes to this playbook will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.4.0](https://github.com/tansuasici/agentic-playbook-kit/compare/v1.3.0...v1.4.0) (2026-12-29)


### Features

* record the version of a `--skills-only` install in `.agents/kits/playbook-kit/VERSION`. Run `init --upgrade` to add it to an existing install ([#19](https://github.com/tansuasici/agentic-playbook-kit/issues/19)) ([9d7e2af](https://github.com/tansuasici/agentic-playbook-kit/commit/9d7e2af))


### Documentation

* speak to any AI agent, not only Claude Code, in the README, the package descriptions and the commit and pull request examples ([#18](https://github.com/tansuasici/agentic-playbook-kit/issues/18)) ([1006b09](https://github.com/tansuasici/agentic-playbook-kit/commit/1006b09))

## [1.3.0](https://github.com/tansuasici/agentic-playbook-kit/compare/v1.2.0...v1.3.0) (2026-12-29)

The first version on npm. The `npx` command in the 1.2.0 notes never worked, because 1.2.0 wasn't published there.


### Features

* rename the kit from Claude Playbook Kit to Agentic Playbook Kit. The npm package is `@tansuasici/agentic-playbook-kit`; the short command `cpk` and the plugin name `playbook-kit` stay the same

## [1.2.0](https://github.com/tansuasici/claude-playbook-kit/compare/v1.1.1...v1.2.0) (2026-12-29)

The project is now called Claude Playbook Kit; it was dev-playbook ([#9](https://github.com/tansuasici/claude-playbook-kit/issues/9)) ([a14f5b3](https://github.com/tansuasici/claude-playbook-kit/commit/a14f5b30d52ac17ad0f71dcdff0178c11d51bb08)).


### Features

* install with `npx @tansuasici/claude-playbook-kit init` or as the `playbook-kit` plugin ([#12](https://github.com/tansuasici/claude-playbook-kit/issues/12)) ([25f95e4](https://github.com/tansuasici/claude-playbook-kit/commit/25f95e4c1a9ca71e4e3207f241e4dc03fa1d2333))
* add `--skills-only` for agents that read `.agents/skills/` ([#12](https://github.com/tansuasici/claude-playbook-kit/issues/12)) ([25f95e4](https://github.com/tansuasici/claude-playbook-kit/commit/25f95e4c1a9ca71e4e3207f241e4dc03fa1d2333))
* read only the docs that match the task, and use the project's own task tracker first ([#12](https://github.com/tansuasici/claude-playbook-kit/issues/12)) ([25f95e4](https://github.com/tansuasici/claude-playbook-kit/commit/25f95e4c1a9ca71e4e3207f241e4dc03fa1d2333))


### Bug Fixes

* **multi-tenancy:** add a real row-level security policy, check the tenant against the user's memberships, and put the tenant in cache keys ([#13](https://github.com/tansuasici/claude-playbook-kit/issues/13)) ([8fec86c](https://github.com/tansuasici/claude-playbook-kit/commit/8fec86c8f11558f463ac9ef0d6d7843b2c88ec4f))
* **incident response:** make the rollback steps start the previous version ([#13](https://github.com/tansuasici/claude-playbook-kit/issues/13)) ([8fec86c](https://github.com/tansuasici/claude-playbook-kit/commit/8fec86c8f11558f463ac9ef0d6d7843b2c88ec4f))
* **git rules:** squash every PR, allow no direct pushes to `main`, and write PR titles like commit messages ([#13](https://github.com/tansuasici/claude-playbook-kit/issues/13)) ([8fec86c](https://github.com/tansuasici/claude-playbook-kit/commit/8fec86c8f11558f463ac9ef0d6d7843b2c88ec4f))
* **AI agents:** list what an agent asks about before it acts ([#13](https://github.com/tansuasici/claude-playbook-kit/issues/13)) ([8fec86c](https://github.com/tansuasici/claude-playbook-kit/commit/8fec86c8f11558f463ac9ef0d6d7843b2c88ec4f))
* **samples:** fix the .NET middleware, Dockerfile and `.dockerignore`, and the .NET, TypeScript and Python settings ([#13](https://github.com/tansuasici/claude-playbook-kit/issues/13)) ([8fec86c](https://github.com/tansuasici/claude-playbook-kit/commit/8fec86c8f11558f463ac9ef0d6d7843b2c88ec4f))
* **labels:** drop the unsupported `github-label-sync` ([#13](https://github.com/tansuasici/claude-playbook-kit/issues/13)) ([8fec86c](https://github.com/tansuasici/claude-playbook-kit/commit/8fec86c8f11558f463ac9ef0d6d7843b2c88ec4f))

## [1.1.1](https://github.com/tansuasici/dev-playbook/compare/v1.1.0...v1.1.1) (2026-04-07)


### Bug Fixes

* exclude CHANGELOG.md from markdownlint CI ([97214e4](https://github.com/tansuasici/dev-playbook/commit/97214e497ffb2fc2c0bd948369f620f583b67b66))

## [1.1.0](https://github.com/tansuasici/dev-playbook/compare/v1.0.0...v1.1.0) (2026-04-07)


### Features

* add 12 new guides — code review, API design, testing, logging, docker, incidents, and more ([bd43392](https://github.com/tansuasici/dev-playbook/commit/bd43392e7cb9007b6f9223e1f0a039e63b328218))
* add open-source infrastructure and 7 new convention guides ([c739cfc](https://github.com/tansuasici/dev-playbook/commit/c739cfc65e229dfd5fb8314823c5c05e7734d9da))
* add PR review outcomes flow (approve, comment, decline) ([71fc964](https://github.com/tansuasici/dev-playbook/commit/71fc96428ee47b7ab50cb484ad9d242fb8584102))
* initialize dev-playbook with full development standards ([11adf4b](https://github.com/tansuasici/dev-playbook/commit/11adf4ba49dd4eba9d834fc9621e4ddeddfc7775))


### Bug Fixes

* correct relative path to CONTRIBUTING.md in PR template ([a1a1f72](https://github.com/tansuasici/dev-playbook/commit/a1a1f72e681015f6529c8682082e599b1dd10973))
* replace angle-bracket URL with plain text for MDX compatibility ([8791153](https://github.com/tansuasici/dev-playbook/commit/87911530f9dc43d1bd8b44f9d5681c9696eb2f52))
* resolve 145 markdownlint errors across all docs ([5e4d5a4](https://github.com/tansuasici/dev-playbook/commit/5e4d5a47f06baeba5add68581f2bccd4ab00eb96))
* resolve broken links and lint errors from review feedback ([0a6343a](https://github.com/tansuasici/dev-playbook/commit/0a6343a17a5f4dd7b7a8c31fe79ee340ef14724b))

## [1.0.0] - 2025-03-16

### Added

- **Process guides**: branching, commits, issues, pull requests, code review, CI/CD, board workflow, incident response, dependency management
- **Convention guides**: .NET, Next.js, Python, naming, API design, API error format, testing, logging, Docker, git hooks, observability, environment management, documentation, error handling, performance, accessibility, i18n
- **Architecture guides**: ADR, database, security, multi-tenancy
- **Checklists**: new project setup, onboarding, pre-merge, release, security audit
- **Templates**: feature issue, bug issue, PR template, CLAUDE.md starter
- **Open-source infrastructure**: LICENSE (MIT), CONTRIBUTING.md, CODE_OF_CONDUCT.md
- **GitHub integration**: issue templates (YAML), PR template, CI workflow (markdown lint + link check)
- **Standard label set**: labels.yml with type, priority, status categories
