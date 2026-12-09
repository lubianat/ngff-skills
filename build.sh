#!/usr/bin/env bash
# Regenerate plugins/ngff/skills/ from an ome/ngff-spec clone (one release branch per version).
# Usage: build.sh [path-to-ngff-spec-clone]
set -euo pipefail
SPEC=$(realpath "${1:-ngff-spec}")
VERSIONS="0.4 0.5 0.6"  # ponytail: hand-listed; add a version here when ngff-spec cuts a release branch
cd "$(dirname "$0")"
for V in $VERSIONS; do
  REF=origin/$V
  OUT=plugins/ngff/skills/ngff-${V//./-}
  rm -rf "$OUT" && mkdir -p "$OUT"
  git -C "$SPEC" archive "$REF" index.md schemas examples | tar -x -C "$OUT"
  mv "$OUT/index.md" "$OUT/spec.md"
  cp templates/validate.py "$OUT/"
  sed "s/__VERSION__/$V/g; s/__SLUG__/${V//./-}/g; s/__SHA__/$(git -C "$SPEC" rev-parse --short "$REF")/g" \
    templates/SKILL.md > "$OUT/SKILL.md"
done
