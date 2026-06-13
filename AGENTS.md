## What This Is

Markdown-based CV and cover-letter system. Each application is a folder under `jobs/<slug>/`. Shared content lives in `sections/`. Rendered to PDF via Pandoc + WeasyPrint (`build.sh`).

The bundled demo (fictional Jordan Rivera) lives in `sample/`. An allowlist `.gitignore` ensures only shareable paths are tracked — your `sections/`, real `jobs/<slug>/`, PDFs, and `assets/photo.png` stay local.

NEVER read these folders: `.build`, `jobs/<job-slug>/out`, `sample/jobs/<job-slug>/out`, `assets` (binary), `archive`.

## Workspace Structure

```
sections/              your real CV content (gitignored)
jobs/
  _template/           starter for new applications (tracked)
  <job-slug>/          your applications (gitignored)
    manifest.yaml
    cover-letter.md
    overrides/
    out/               rendered PDFs (gitignored)
sample/
  sections/            fictional demo CV (Jordan Rivera, tracked)
  jobs/
    example-acme-engineer/   worked demo application (tracked)
assets/                placeholder photo, fonts, icons, CSS
templates/             Pandoc HTML templates
scripts/
  setup.sh             bootstrap sections/ from sample/
build.sh               composes markdown and renders PDFs
.cursor/skills/
  new-cv-application/  agent skill for creating job applications
```

## Job resolution

- If `jobs/<slug>/manifest.yaml` exists, use `jobs/<slug>/`.
- Otherwise use `sample/jobs/<slug>/`.

## Section resolution

**Sample job** (`sample/jobs/<slug>/`):

1. `sample/jobs/<slug>/overrides/<name>.md`
2. `sample/sections/<name>.md`

**Real job** (`jobs/<slug>/`):

1. `jobs/<slug>/overrides/<name>.md`
2. `sections/<name>.md`

Per-job `overrides/style.css` is loaded when present.

## To modify an application

Read the job folder and the relevant shared sections. Add or edit overrides as needed. Run `./build.sh <job-slug>` to render PDFs to `<job-dir>/out/`.

Build targets: `cv`, `letter`, or `all` (default).

## Manifest sections

Each `sections:` entry in `manifest.yaml` is either:

- a **string** (`summary`, `experience`, …) → includes that section
- a **two-col block**:
  ```yaml
  - two-col:
      left: education
      right: achievements
  ```

## Markdown conventions

Section headings carry an icon class: `## Work Experience {.icon-briefcase}`

Icons: `briefcase`, `education`, `globe`, `star`, `tasks`, `laptop`.

Role entries:

```markdown
### Senior Developer — Example Corp {.role}
<p class="meta">City · Since Jan 2024<span class="tech">Python · SQL</span></p>

- bullet one
```

See `sample/sections/` and `sample/jobs/example-acme-engineer/` for examples.
