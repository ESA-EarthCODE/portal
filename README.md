# EarthCODE Portal

Official repository for the **ESA EarthCODE Portal** — live at **[https://earthcode.esa.int](https://earthcode.esa.int)**.

The EarthCODE community portal provides an entry point to collaborative Earth system science tools, data collections, workflows, community guidelines, and open documentation helping researchers adopt FAIR and Open Science principles.

---

## Quick Start (Local Development)

### Using Node.js (Node 20+)

```bash
npm ci
npm run dev
```

Build and preview the production static site:

```bash
npm run build
npm run preview
```

### Using Docker

```bash
docker run -it --rm -v ./:/d/ -p 127.0.0.1:5173:5173 node:20 bash
cd /d/
npm ci
npm run dev
```

> **Note:** When building the runtime `Dockerfile`, run `npm ci && npm run build` first so `.vitepress/dist` is populated before `docker build`.

---

## Contributing & Releases

- **[Contributing & Content Editor Guide (`CONTRIBUTING.md`)](./CONTRIBUTING.md):** How to edit blog posts vs. website pages, preview PRs on the shared **Testing** environment with the `deploy:testing` label, follow Conventional Commits, and run the **Staging** RC → **Production** release promotion pipeline.
- **[AI Agent Guidelines (`AGENTS.md`)](./AGENTS.md):** Architecture notes, verification steps, and repository constraints for AI coding assistants.
