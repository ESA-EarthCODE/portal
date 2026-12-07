# Agent Guidelines for EarthCODE Portal

This document provides repository-specific context, constraints, and operational rules for AI coding agents working on `ESA-EarthCODE/portal`.

---

## 1. Project Overview & Architecture
- **Production URL:** [https://earthcode.esa.int](https://earthcode.esa.int)
- **Stack:** [VitePress](https://vitepress.dev/) (`vitepress` + Vue 3), `@eox/pages-theme-esa`, `@eox/esa-ui`, and `@eox/storytelling`.
- **Key Directories:**
  - `pages/` — Markdown content pages, JSON data (`integrated-platforms.json`), blog posts (`pages/blog/`), community pages (`pages/community/`), data collections (`pages/data-collections/`), and static assets (`pages/public/`).
  - `.vitepress/` — VitePress site configuration (`config.mjs`) and custom theme/Vue components (`.vitepress/theme/`).
  - `Dockerfile` — Thin `nginx:alpine` runtime image that copies pre-built `.vitepress/dist/.` into `/usr/share/nginx/html`.
  - `.github/workflows/` — Standardized GitHub Actions pipelines (`ci.yml`, `deploy-testing.yml`, `release.yml`).
  - `cliff.toml` — `git-cliff` changelog and release-notes configuration.

---

## 2. Public Repository Privacy Constraint
- This repository is **PUBLIC on GitHub**.
- **NEVER** commit, hardcode, or mention internal Testing or Staging URLs, internal cluster hostnames, or private GitLab repository URLs anywhere in code, workflows, PR comments, commit messages, or documentation.
- Refer to the **Testing** and **Staging** environments conceptually by name only, and link exclusively to the public Production URL (`https://earthcode.esa.int`).

---

## 3. Local Build & Verification Rules
Before committing or opening a PR, always run:
```bash
npm ci
npm run build
```
- `npm run build` compiles VitePress into `.vitepress/dist` and catches invalid YAML frontmatter, broken Vue template expressions in Markdown, and missing imports.
- **Docker Build Note:** Because `Dockerfile` copies `.vitepress/dist/.` directly into Nginx, `npm ci && npm run build` **must always be executed before `docker build`**.

---

## 4. Branching, Commits & CI/CD Conventions
- **Single Default Branch:** Target all Pull Requests against `main`. Do not create or push to long-lived `staging` or `testing` branches.
- **Conventional Commits:** Prefix commits and PR titles with `feat:`, `fix:`, `docs:`, `refactor:`, `perf:`, `chore:`, or `ci:`.
  - Note: `cliff.toml` sets `filter_unconventional = false` so non-conventional content commits from web editors are preserved under *Content & Other Updates*. Do not set `filter_unconventional = true`.
- **Workflows:**
  - `ci.yml` — Runs `npm ci && npm run build` on pushes to `main` and all PRs.
  - `deploy-testing.yml` — Triggered when a collaborator applies the `deploy:testing` label to a PR (or via `workflow_dispatch`). Builds and pushes `ghcr.io/esa-earthcode/portal:testing-<unix-timestamp>` for the shared Testing environment.
  - `release.yml` — Manual `workflow_dispatch` workflow on `main` or `hotfix/*`:
    - `mode: prerelease` cuts `vX.Y.Z-rc.N`, builds & pushes the GHCR image once, and publishes a GitHub Pre-release (auto-deployed to Staging).
    - `mode: promote` performs a **zero-rebuild** OCI manifest retag (`docker buildx imagetools create`) from `vX.Y.Z-rc.N` to `vX.Y.Z`, updates `CHANGELOG.md`, and publishes the official Production GitHub Release.
