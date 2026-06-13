# Example application — Acme Corp, Senior Software Engineer

This folder is a **fully worked example** showing how one job application is set up. All names and details are fictional. It lives under `sample/` because it is safe to share.

## Build PDFs

```bash
./build.sh example-acme-engineer
```

Outputs:

- `sample/jobs/example-acme-engineer/out/cv.pdf`
- `sample/jobs/example-acme-engineer/out/cover-letter.pdf`

## What this example demonstrates

- **`manifest.yaml`** — contact details, section order, and a two-column layout for education + achievements.
- **`cover-letter.md`** — letter-specific frontmatter (`subject`, `recipient`, `closing`) plus the letter body.
- **`overrides/summary.md`** — a per-job replacement of the shared `sample/sections/summary.md`.
- **`overrides/style.css`** — a per-job accent color tweak.

Shared sections (`experience`, `education`, etc.) come from `sample/sections/` unless you add more files under `overrides/`.

## Start your own application

```bash
./scripts/setup.sh
cp -R jobs/_template jobs/<your-job-slug>
# edit manifest.yaml and cover-letter.md under jobs/<your-job-slug>/
./build.sh <your-job-slug>
```
