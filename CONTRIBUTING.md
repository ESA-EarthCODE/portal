# Contributing to EarthCODE Portal

Thank you for contributing to the **EarthCODE Portal** ([https://earthcode.esa.int](https://earthcode.esa.int))! This guide covers day-to-day workflows for content editors, developers, and maintainers.

---

## 1. Content Editor Guide (Blog Posts vs. Website Pages)

### A. Editing Blog Posts vs. Website Pages

- **Blog Posts (`pages/blog/*.md`):**
  - You can draft and edit blog posts directly in the **EarthCODE Blog Editor**, which provides a guided form, image upload support, and a live Markdown preview before opening a Pull Request on GitHub.
  - You can also edit or review `pages/blog/*.md` files directly on GitHub via Pull Requests.
- **Website Pages (`pages/*.md`, `pages/community/**`, `pages/data-collections/**`, etc.):**
  - General website pages, navigation, and data collection pages are edited via **GitHub Pull Requests** (either through the GitHub web editor or a local Git checkout).

### B. Automated PR Build Checks (`CI`)

Every Pull Request automatically runs the **`CI`** workflow (`npm ci && npm run build`).

- This verifies that all Markdown frontmatter (`---`), embedded HTML/Vue components, and internal structure compile cleanly in VitePress **before** changes can be merged into `main`.
- If the `CI` check fails on your PR, click **Details** next to the check on GitHub to see the exact file and line number with a formatting or frontmatter issue.

### C. Previewing a Pull Request on the Testing Environment

Need to preview how your Pull Request looks on a live server before merging?

1. Ask a maintainer/collaborator (or apply it yourself if you have Triage/Write access) to add the **`deploy:testing`** label to the Pull Request.
2. GitHub Actions will build your PR (including fork PRs) and push a `testing-<timestamp>` container image, posting a confirmation comment on your PR once complete.
3. Within ~1 minute, your changes will be deployed to the shared internal **Testing** environment.

> **Important:** The **Testing** environment is a single shared preview environment across contributors. Deploying another PR or branch to Testing will overwrite the previous preview. If you push new commits to your PR, simply **remove and re-add the `deploy:testing` label** (or trigger the _Deploy to Testing_ workflow manually) to refresh it.

---

## 2. Local Development & Verification

### Prerequisites

- **Node.js 20+** and **npm** (or Docker with `node:20`)

### Setup & Commands

```bash
# Install exact dependencies from package-lock.json
npm ci

# Start the local VitePress development server with hot reload
npm run dev

# Build the production static site into .vitepress/dist
npm run build

# Preview the production build locally
npm run preview

# Format Markdown, JS, Vue, and CSS files with Prettier
npm run format
```

Always ensure `npm run build` succeeds locally before opening or merging a Pull Request.

---

## 3. Branching, Conventional Commits & Pull Requests

### Single Default Branch (`main`)

- `main` is the single default integration branch. There are **no** long-lived `staging` or `testing` Git branches.
- Create short-lived feature or content branches off `main` (e.g., `feat/datacube-cards`, `fix/navbar-links`, `docs/egu-blog-post`) and open a Pull Request targeting `main`.

### Commit Messages & Squash Merging

- We encourage [Conventional Commits](https://www.conventionalcommits.org/) for developer changes and PR titles:
  - `feat:` — New portal features, components, or sections
  - `fix:` — Bug fixes, broken links, or layout fixes
  - `docs:` — Documentation or copy updates
  - `perf:` / `refactor:` — Performance improvements or code restructuring
  - `chore:` / `ci:` — Tooling, dependencies, or workflow updates
- **Squash & Merge:** Use **Squash and merge** on GitHub with a clear PR title so `main` keeps a clean, readable history.
- **Content Editor Friendly:** Free-form content commits from the GitHub web UI or Blog Editor (e.g., `Update ocean_hackathon_blog.md`) are **never dropped**—our changelog generator (`git-cliff`) automatically captures them under **📝 Content & Other Updates**.

---

## 4. Release, Staging & Production Promotion Workflow

Deployments to **Staging** and **Production** ([https://earthcode.esa.int](https://earthcode.esa.int)) are tag-driven via the **Release & Promote** GitHub Actions workflow (`.github/workflows/release.yml`):

### Step 1: Cut a Release Candidate for Staging (`mode: prerelease`)

1. Go to **Actions → Release & Promote → Run workflow** on `main`.
2. Choose:
   - `mode`: **`prerelease`**
   - `bump`:
     - Pick `minor` or `patch` (or `major`) when starting a new release cycle from a stable version (e.g., `2.1.13` → `2.2.0-rc.1` or `2.1.14-rc.1`).
     - Pick `prerelease` when iterating on an active Release Candidate (e.g., `2.2.0-rc.1` → `2.2.0-rc.2`).
3. The workflow bumps `package.json`, pushes tag `vX.Y.Z-rc.N`, builds and publishes `ghcr.io/esa-earthcode/portal:vX.Y.Z-rc.N`, creates a **GitHub Pre-release** with full candidate release notes since the last stable release, and automatically deploys to the internal **Staging** environment for review and ESA sign-off.

### Step 2: Promote Approved RC to Production (`mode: promote`)

Once the Release Candidate on **Staging** is approved:

1. Go to **Actions → Release & Promote → Run workflow** on `main`.
2. Choose:
   - `mode`: **`promote`**
   - Leave `version_override` empty to promote the current `package.json` RC (or specify an explicit RC tag such as `v2.2.0-rc.2`).
3. **Zero Docker Rebuild:** The workflow re-tags the exact approved GHCR OCI image digest from `vX.Y.Z-rc.N` to `vX.Y.Z` (and `:latest`), updates `package.json` and `CHANGELOG.md` with consolidated release notes (ignoring intermediate `-rc.*` tags), pushes tag `vX.Y.Z`, publishes the official **Latest** GitHub Release, and automatically rolls out to **Production** ([https://earthcode.esa.int](https://earthcode.esa.int)).

### Hotfix Procedure (When Staging Has an Unapproved `-rc.N`)

If `main` / Staging currently has unapproved `v2.2.0-rc.N` changes and an urgent fix is needed on Production (currently running `v2.1.13`):

1. Create a hotfix branch from the current Production tag:
   ```bash
   git checkout -b hotfix/2.1.14 v2.1.13
   ```
2. Commit/cherry-pick the fix onto `hotfix/2.1.14` and push the branch.
3. Run **Release & Promote** on branch `hotfix/2.1.14`:
   - First run `mode: prerelease` (`bump: patch`) to cut `v2.1.14-rc.1` (and optionally test via `deploy:testing` if Staging is occupied by `v2.2.0-rc.N`).
   - Then run `mode: promote` on `hotfix/2.1.14` to promote `v2.1.14` to Production (note: `hotfix/*` promotions do not overwrite `:latest` and set GitHub Release `make_latest: legacy` if `main` is ahead).
4. Cherry-pick the hotfix commit(s) back into `main` and cut the next `-rc` on `main`.

---

## 5. Security Auditing & Dependency Updates

### A. Grouped Dependabot Updates (`.github/dependabot.yml`)

To keep base images, dependencies, and CI actions patched with minimal review toil:

- **Docker (`weekly`, `chore(deps)`):** Checks `Dockerfile` weekly so patched `nginx` Alpine tags land promptly.
- **npm (`monthly`, `chore(deps)`):** Bundles routine `minor` and `patch` updates into a single monthly `npm-minor-and-patch` Pull Request, while GitHub **Dependabot security updates** still open immediate PRs whenever a security advisory affects a dependency.
- **GitHub Actions (`monthly`, `ci(deps)`):** Bundles workflow action updates into a single monthly `github-actions` Pull Request.

### B. Automated Security Audit Workflow (`.github/workflows/security.yml`)

The **Security Audit** workflow enforces runtime dependency and container security without disrupting content editors:

- **Path-Scoped + Weekly Schedule:** Runs on pushes/PRs touching `Dockerfile`, `package.json`, `package-lock.json`, or `.github/workflows/security.yml`, on a weekly schedule (**Mondays 06:00 UTC**), and via manual `workflow_dispatch`. Pure Markdown/blog/content PRs are never slowed down or blocked by unrelated upstream CVE database updates.
- **Checks Enforced:**
  1. `npm audit --omit=dev --audit-level=high` — Audits production dependencies for `HIGH`/`CRITICAL` advisories (excluding build-only `devDependencies` noise).
  2. **Hardened Container Build & Trivy Scan** — Builds the production Docker image (which runs `apk upgrade --no-cache` to pull the latest Alpine OS security patches), uploads a Trivy SARIF report to **GitHub Security → Code scanning**, and fails the run if any fixable `HIGH` or `CRITICAL` OS/library CVE is present.

### C. Recommended GitHub Repository Security Settings

Maintainers should ensure the following one-time toggles are enabled under **Settings → Code security**:

- **Dependabot alerts** and **Dependabot security updates**
- **Secret scanning** and **Push protection**
- **CodeQL analysis** (_Default setup_ for JavaScript/TypeScript)
