# CV & cover letter builder

Turn markdown text files into polished CV and cover-letter PDFs. Open this folder in an editor with a coding agent, tell it to **follow `AGENTS.md`**, and let it handle the file editing. You review the PDFs before sending.

Edit `sections/` and `jobs/` for your real CV. The bundled demo lives in `sample/` (fictional Jordan Rivera). An allowlist `.gitignore` ensures only shareable files can be committed — your personal content stays local.

## Quick start

One-time setup — copies the sample sections as a starting point:

```sh
./scripts/setup.sh
```

Then edit `sections/`, create an application, and build:

```sh
cp -R jobs/_template jobs/acme-senior-engineer
# edit jobs/acme-senior-engineer/manifest.yaml and cover-letter.md
./build.sh acme-senior-engineer
```

PDFs appear in `jobs/acme-senior-engineer/out/`.

You can also ask a coding agent: *"Follow AGENTS.md, read my old CV, and fill in `sections/`."*

## 1. Install (one-time)

On a Mac, open **Terminal**, go to this project folder, and run:

```sh
brew install pandoc weasyprint yq
```

**Linux** (Debian/Ubuntu):

```sh
sudo apt install pandoc weasyprint
sudo snap install yq   # mikefarah/yq — needed for manifest.yaml parsing
```

On other distros, install `pandoc`, `weasyprint`, and [yq](https://github.com/mikefarah/yq#install) (the mikefarah version, not the older Python `yq`).

**Windows:** use [WSL](https://learn.microsoft.com/en-us/windows/wsl/) and install there.

## 2. Check it works

From the project folder:

```sh
./build.sh example-acme-engineer
```

Open `sample/jobs/example-acme-engineer/out/cv.pdf` and `sample/jobs/example-acme-engineer/out/cover-letter.pdf`. If both open, you're set.

## 3. Where your content goes

| What | Where | Notes |
|------|-------|-------|
| **Your CV content** | `sections/` | Work history, education, skills, etc. Gitignored — never committed. Run `./scripts/setup.sh` on first use. |
| **Demo content** | `sample/sections/` | Fictional Jordan Rivera — safe to share, tracked in git. |
| **Your photo** | `assets/photo.png` | Optional. Set `photo: assets/photo.png` in `manifest.yaml`. Gitignored. Remove or comment out `photo:` to skip. |
| **Contact details & CV layout** | `jobs/<slug>/manifest.yaml` | Name, email, phone, address, LinkedIn, GitHub, citizenship, header languages, photo path, and which sections appear on the CV (and in what order). Gitignored (except `jobs/_template/`). |
| **Cover letter** | `jobs/<slug>/cover-letter.md` | Letter body plus frontmatter: `subject`, `recipient`, `closing`. |
| **Per-job CV tweaks** | `jobs/<slug>/overrides/` | Drop a file here to replace one shared section for this job only. Add `overrides/style.css` to change the accent color. |
| **PDF layout** | `templates/` | HTML templates for the CV and cover letter. Rarely needs editing. |
| **Global styling** | `assets/style.css`, `assets/print.css` | Fonts, spacing, and colors for all applications. |

**Getting started with an agent:** paste your background inline, attach an old CV, or point the agent at a file — e.g. “follow `AGENTS.md`, read my old CV, and fill in `sections/`”. For new applications: pass a job posting and ask it to copy `jobs/_template`, tailor overrides, and write the cover letter.

**New application?** Copy `jobs/_template` to `jobs/<your-slug>/`, then edit that folder's `manifest.yaml` and `cover-letter.md`.

See `sample/jobs/example-acme-engineer/` for a filled-in fictional example with an override.

### What gets committed

The repo uses an allowlist `.gitignore`: only shareable paths are tracked (`sample/`, `jobs/_template/`, `.cursor/skills/`, templates, assets, scripts, docs). Your `sections/`, real `jobs/<slug>/`, PDFs, and `assets/photo.png` are gitignored.

| What | Tracked (shareable) | Gitignored (local only) |
|------|---------------------|-------------------------|
| Shared sections | `sample/sections/` | `sections/` |
| Applications | `sample/jobs/example-acme-engineer/`, `jobs/_template/` | `jobs/<slug>/` |
| Photo | `assets/photo.placeholder.png` | `assets/photo.png` |

`./build.sh <slug>` works the same for both; sample jobs are listed as `(sample)` when you run `./build.sh` with no arguments.

### Built-in sections

Each name below maps to `sections/<name>.md` (or an override). Add any file to `sections/` and reference it in `manifest.yaml`.

| Section | File | Typical content |
|---------|------|-----------------|
| Summary | `summary.md` | Short intro paragraph |
| Experience | `experience.md` | Roles, bullets, tech tags |
| Education | `education.md` | Degrees and institutions |
| Achievements | `achievements.md` | Awards, certifications, talks |
| Projects | `projects.md` | Notable projects outside employment |
| Skills | `skills.md` | Skill list or tags |
| Languages | `languages.md` | Language table with proficiency |

**Two columns:** place two sections side-by-side in the manifest:

```yaml
- two-col:
    left: education
    right: achievements
```

Optional column widths: `ratio: "1fr 2fr"` on the `two-col` block.

### Languages — two places

- **`meta.languages`** in `manifest.yaml` — short line in the CV header (e.g. “English (native), German (C1)”).
- **`sections/languages.md`** — full languages section with a table.

Use one or both; avoid duplicating the same information unless you want it in both places.

## Writing CV content

Section headings use an icon class, e.g. `## Work Experience {.icon-briefcase}`. Icons: `briefcase`, `education`, `globe`, `star`, `tasks`, `laptop`.

Role entries:

```markdown
### Senior Developer — Example Corp {.role}
<p class="meta">City · Since Jan 2024<span class="tech">Python · SQL</span></p>

- bullet one
```

Full conventions and examples are in `AGENTS.md` and `sample/sections/`.

## 4. Create an application

Ask your coding agent (say **"follow AGENTS.md"** or **"new application"** — the project skill walks through the steps):

```
Run ./scripts/setup.sh if I haven't yet.
Replace the sample in sections/ with my background.
[attach or paste your old CV, or paste experience, education, and skills]

Then copy jobs/_template to jobs/<company-role-slug> for [role] at [company].
Fill in manifest.yaml and cover-letter.md. Tailor overrides for this posting:
[paste job posting URL or text]

Run ./build.sh <company-role-slug>
```

Pick a short folder name for `<company-role-slug>`, e.g. `acme-senior-engineer`.

## 5. Build and review

```sh
./build.sh <company-role-slug>
```

PDFs appear in `<job-dir>/out/`.

Build only the CV or only the letter:

```sh
./build.sh <company-role-slug> cv
./build.sh <company-role-slug> letter
```

Always open the PDFs and check them before sending.

## Need help?

- Ask the agent: "Something failed when building `<slug>` — fix it and rebuild."
- Run `./build.sh` with no arguments to list applications.
- See `sample/jobs/example-acme-engineer/` for a complete fictional example.

**Common build errors:**

- `section 'foo' not found` — add `sections/foo.md` or an override, or remove `foo` from `manifest.yaml`.
- `command not found: pandoc` / `weasyprint` / `yq` — install dependencies (step 1).
- Broken photo on the PDF — check the `photo:` path in `manifest.yaml`, or remove `photo:` to skip it.
