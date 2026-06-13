---
name: new-cv-application
description: Create or tailor a CV job application in this markdown CV builder. Use when the user pastes a job posting, asks to apply for a role, set up a new application, or tailor a CV or cover letter for a specific company.
---

# New CV application

Follow [AGENTS.md](../../../AGENTS.md) for repo layout and markdown conventions. This skill is the procedure for one new application.

## Privacy

- Edit `sections/` and `jobs/<slug>/` only — both are gitignored.
- Never edit `sample/` (tracked demo content).
- Never stage or commit `sections/`, `jobs/<slug>/`, `**/out/`, `*.pdf`, or `assets/photo.png`.

## Workflow

Copy this checklist and mark steps as you go:

```
- [ ] 1. Read job posting and sections/
- [ ] 2. Choose slug and copy template
- [ ] 3. Fill manifest.yaml
- [ ] 4. Write cover-letter.md
- [ ] 5. Add overrides (if needed)
- [ ] 6. Build and fix errors
- [ ] 7. Summarize for user review
```

### 1. Read context

- Read the job posting (URL or pasted text).
- Read `sections/` for shared CV content.
- Skim `sample/jobs/example-acme-engineer/` for a worked example.

If `sections/` is empty, run `./scripts/setup.sh` first, then replace sample content with the user's real background.

### 2. Slug and scaffold

Pick a short kebab-case slug: `company-role`, e.g. `acme-senior-engineer`.

```sh
cp -R jobs/_template "jobs/<slug>"
```

Do not overwrite an existing folder — ask if the slug already exists.

### 3. manifest.yaml

Edit `jobs/<slug>/manifest.yaml`:

- **meta** — user's real contact details (from an existing application or `sections/` context if known).
- **role**, **company** — target role and employer.
- **date** — today's date (`YYYY-MM-DD`).
- **photo** — `assets/photo.png` if the user has a headshot; otherwise comment out or use placeholder.
- **sections** — order and inclusion. Match the posting:
  - Drop irrelevant sections (e.g. omit `projects` for a research role).
  - Use `two-col` for education + achievements when space is tight.
  - Add sections only if `sections/<name>.md` exists or you will create an override.

### 4. cover-letter.md

Edit `jobs/<slug>/cover-letter.md`:

```markdown
---
subject: "Application for <Role>"
recipient: |
  <Company>
  Hiring Team
  <City or Remote>
closing: Best regards,
---

Dear hiring team,
...
```

- Mirror language from the job posting.
- Lead with 2–3 concrete matches to requirements.
- Keep to one page; reference the attached CV, do not duplicate it.

### 5. Overrides (when to use)

| Override | Use when |
|----------|----------|
| `overrides/summary.md` | Role needs a different positioning angle |
| `overrides/experience.md` | Reorder roles, trim bullets, or emphasize relevant work |
| `overrides/skills.md` | Posting highlights specific tech or domains |
| `overrides/style.css` | Optional accent color tweak |

Prefer overrides over editing `sections/` when changes apply to this job only.

Role entry format (see AGENTS.md):

```markdown
### Title — Company {.role}
<p class="meta">City · Dates<span class="tech">Skill · Skill</span></p>

- bullet aligned to posting
```

### 6. Build

```sh
./build.sh <slug>
```

Fix errors before finishing:

- `section 'foo' not found` — add override or `sections/foo.md`, or remove from manifest.
- Missing deps — user needs `pandoc`, `weasyprint`, `yq`.
- Broken photo — fix `photo:` path or remove it.

PDFs land in `jobs/<slug>/out/cv.pdf` and `cover-letter.pdf`.

### 7. Hand off to user

Tell the user:

- Slug and folder path
- Which sections were overridden vs shared
- PDF paths to open and review
- Anything you couldn't infer (salary, start date, missing background)

## Slug examples

| Posting | Slug |
|---------|------|
| Senior Engineer at Acme Corp | `acme-senior-engineer` |
| TPM, Tech Foundations at Google | `google-tpm-tech-foundations` |
| Research Scientist at Anthropic | `anthropic-research-scientist` |
