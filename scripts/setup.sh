#!/usr/bin/env bash
# Bootstrap local CV content from the bundled sample.
# Safe to run more than once — skips files that already exist.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

mkdir -p sections

copied=0
for f in sample/sections/*.md; do
  [[ -f "$f" ]] || continue
  dest="sections/$(basename "$f")"
  if [[ ! -f "$dest" ]]; then
    cp "$f" "$dest"
    echo "  created $dest"
    copied=$((copied + 1))
  fi
done

echo
if [[ $copied -eq 0 ]]; then
  echo "sections/ already set up. Edit sections/ and create jobs/<slug>/ for applications."
else
  echo "Done. Edit sections/ with your details, then:"
  echo "  cp -R jobs/_template jobs/<your-job-slug>"
  echo "  ./build.sh <your-job-slug>"
fi
