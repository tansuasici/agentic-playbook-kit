# Releasing

How a new version of this repo gets out. A release is a version bump, a `CHANGELOG.md` entry, a `vX.Y.Z` tag, a GitHub Release and an npm publish. The plugin needs no publish step: Claude Code reads it from this repo.

The version lives in these places, and they must match (`scripts/check-plugin.sh` checks all but the changelog):

- `VERSION`: the line ends in `# x-release-please-version`. Keep that marker.
- `package.json`, `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` (twice)
- `.release-please-manifest.json`
- The newest heading in `CHANGELOG.md`

The website reads `VERSION` at build time, so the version badge on agenticplaybookkit.tansuasici.com only changes after the site is rebuilt.

## Checks before every push

```bash
bash scripts/validate.sh   # plugin, skills, JSON, shell scripts, installer tests
bash scripts/lint.sh       # markdownlint and links
```

CI runs only the second one.

## Normal path: release-please

`.github/workflows/release.yml` runs on every push to `main`. It uses the self-hosted runner (`[self-hosted, claudeplaybookkit]`).

1. Merge PRs into `main` with Conventional Commit titles (`feat:`, `fix:`, `docs:`…). Only `feat` and `fix` trigger a release.
2. release-please opens or updates a PR named `chore(main): release X.Y.Z`. The PR bumps every version file, updates the manifest and writes the changelog.
3. The same workflow runs markdownlint and the link check on that PR and reports them as status checks.
4. Read the changelog in the PR, then merge it.
5. On that merge, release-please creates the `vX.Y.Z` tag and the GitHub Release.
6. Publish to npm by hand (below). The workflow doesn't do it.

## Fallback: release by hand

Use this when the runner can't start jobs. Run it from an up-to-date `main`.

1. Pick the version (Semantic Versioning: `fix` → patch, `feat` → minor).
2. Bump it on a branch and open a PR:

   ```bash
   V=1.2.0
   git switch -c chore/release-$V origin/main
   bash scripts/set-version.sh $V
   ```

3. Add a `## [X.Y.Z](compare link) (YYYY-MM-DD)` section to the top of `CHANGELOG.md`, in the same format as the entries below it.
4. Run the checks that CI would run:

   ```bash
   bash scripts/validate.sh && bash scripts/lint.sh
   ```

5. Commit as `chore(main): release X.Y.Z`, then open and merge the PR.
6. Tag the merge commit and publish the release:

   ```bash
   git switch main && git pull
   git tag -a v$V -m "v$V" && git push origin v$V
   gh release create v$V --title "v$V" --notes-file <(awk '/^## \[/{n++} n==1' CHANGELOG.md)
   ```

release-please picks up from the manifest, so its next automated release continues from this version.

## Publish to npm

From a clean `main` at the release commit:

```bash
npm whoami
npm publish --access public
```

npm asks for approval in the browser. Check the result with `npm view @tansuasici/agentic-playbook-kit version`.

## After a release

- Rebuild and deploy the website so the version badge and the docs match the release (`pnpm run deploy` in the web repo).
- Go through [checklists/release.md](checklists/release.md) for anything else your release needs.
