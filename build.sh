#!/usr/bin/env bash
# Render CV and/or cover letter for a job variant.
# Usage: ./build.sh <job-slug> [cv|letter|all]

set -euo pipefail

JOB="${1:-}"
WHICH="${2:-all}"

if [[ -z "$JOB" ]]; then
  echo "Usage: $0 <job-slug> [cv|letter|all]" >&2
  echo "Available jobs:" >&2
  for d in jobs/*/ sample/jobs/*/; do
    [[ -d "$d" ]] || continue
    slug="$(basename "$d")"
    [[ "$slug" == "_template" ]] && continue
    if [[ -f "${d}manifest.yaml" ]]; then
      if [[ "$d" == sample/jobs/* ]]; then
        echo "  $slug  (sample)" >&2
      else
        echo "  $slug" >&2
      fi
    fi
  done
  exit 1
fi

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

SAMPLE_DIR="sample"
if [[ -f "jobs/$JOB/manifest.yaml" ]]; then
  JOB_DIR="jobs/$JOB"
elif [[ -f "$SAMPLE_DIR/jobs/$JOB/manifest.yaml" ]]; then
  JOB_DIR="$SAMPLE_DIR/jobs/$JOB"
else
  echo "error: job '$JOB' not found in jobs/ or sample/jobs/" >&2
  exit 1
fi
BUILD_DIR=".build/$JOB"
OUT_DIR="$JOB_DIR/out"
MANIFEST="$JOB_DIR/manifest.yaml"

# Resolve a section fragment.
# Sample jobs: job override → sample/sections/
# Real jobs:   job override → sections/
resolve_frag() {
  local name="$1"
  local override="$JOB_DIR/overrides/${name}.md"
  if [[ -f "$override" ]]; then
    echo "$override"
    return
  fi
  if [[ "$JOB_DIR" == "$SAMPLE_DIR/jobs/"* ]]; then
    echo "$SAMPLE_DIR/sections/${name}.md"
    return
  fi
  echo "sections/${name}.md"
}

mkdir -p "$BUILD_DIR" "$OUT_DIR"

# Extract meta block as a standalone YAML file for pandoc metadata
yq '.meta' "$MANIFEST" > "$BUILD_DIR/meta.yaml"

# ------- Compose CV markdown -------
compose_cv() {
  local out="$BUILD_DIR/cv.md"
  : > "$out"

  # Optional: inline frontmatter from meta (pandoc will also pick it up from --metadata-file)
  {
    echo '---'
    cat "$BUILD_DIR/meta.yaml"
    echo '---'
    echo
  } >> "$out"

  local count
  count="$(yq '.sections | length' "$MANIFEST")"
  for i in $(seq 0 $((count - 1))); do
    local kind
    kind="$(yq ".sections[$i] | type" "$MANIFEST")"
    if [[ "$kind" == "!!str" ]]; then
      local name frag
      name="$(yq ".sections[$i]" "$MANIFEST")"
      frag="$(resolve_frag "$name")"
      if [[ ! -f "$frag" ]]; then
        echo "error: section '$name' not found at $frag" >&2
        exit 1
      fi
      # Wrap the summary fragment in a .summary div for CSS hook
      if [[ "$name" == "summary" ]]; then
        echo '::: summary'
        cat "$frag"
        echo
        echo ':::'
      else
        cat "$frag"
      fi
      echo
    elif [[ "$kind" == "!!map" ]]; then
      local left right ratio
      left="$(yq ".sections[$i].two-col.left" "$MANIFEST")"
      right="$(yq ".sections[$i].two-col.right" "$MANIFEST")"
      ratio="$(yq ".sections[$i].two-col.ratio // \"\"" "$MANIFEST")"
      if [[ -n "$ratio" ]]; then
        echo "::: {.two-col style=\"grid-template-columns: $ratio;\"}"
      else
        echo '::: two-col'
      fi
      local lfrag rfrag
      lfrag="$(resolve_frag "$left")"
      rfrag="$(resolve_frag "$right")"
      echo '::: col-left'
      cat "$lfrag"
      echo
      echo ':::'
      echo '::: col-right'
      cat "$rfrag"
      echo
      echo ':::'
      echo ':::'
      echo
    fi
  done >> "$out"
}

EXTRA_CSS=""
if [[ -f "$JOB_DIR/overrides/style.css" ]]; then
  EXTRA_CSS="--css $JOB_DIR/overrides/style.css"
fi

render_cv() {
  compose_cv
  pandoc "$BUILD_DIR/cv.md" \
    --template templates/cv.html \
    --metadata-file "$BUILD_DIR/meta.yaml" \
    --css assets/style.css \
    --css assets/print.css \
    $EXTRA_CSS \
    --standalone \
    -o "$BUILD_DIR/cv.html"
  weasyprint "$BUILD_DIR/cv.html" "$OUT_DIR/cv.pdf" --base-url .
  echo "  → $OUT_DIR/cv.pdf"
}

render_letter() {
  local letter_src="$JOB_DIR/cover-letter.md"
  if [[ ! -f "$letter_src" ]]; then
    echo "warning: $letter_src not found — skipping letter" >&2
    return
  fi
  pandoc "$letter_src" \
    --template templates/letter.html \
    --metadata-file "$BUILD_DIR/meta.yaml" \
    --css assets/style.css \
    --css assets/print.css \
    $EXTRA_CSS \
    --standalone \
    -o "$BUILD_DIR/letter.html"
  weasyprint "$BUILD_DIR/letter.html" "$OUT_DIR/cover-letter.pdf" --base-url .
  echo "  → $OUT_DIR/cover-letter.pdf"
}

echo "Building $JOB..."
case "$WHICH" in
  cv)     render_cv ;;
  letter) render_letter ;;
  all)    render_cv; render_letter ;;
  *) echo "error: unknown target '$WHICH' (expected: cv, letter, all)" >&2; exit 1 ;;
esac
echo "Done."
