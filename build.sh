#!/usr/bin/env bash
# Regenerate plugins/ngff/skills/ from the source repositories listed below. Needs git and uv.
# Usage: build.sh [DIR]   DIR holds the source clones; missing ones are cloned, existing ones updated (default: a temporary directory, removed afterwards)
set -euo pipefail
if [[ $# -gt 0 ]]; then SRC=$(realpath "$1"); else SRC=$(mktemp -d); trap 'rm -rf "$SRC"' EXIT; fi
cd "$(dirname "$0")"
for R in ome/ngff-spec ome/ngff German-BioImaging/ome-zarr-{acknowledgments,resources,stories}; do
  D=$SRC/${R#*/}
  if [[ -d $D ]]; then  # reuse a clone, but bring it up to date
    git -C "$D" fetch -q --tags --force --prune origin
    git -C "$D" reset -q --hard origin/HEAD
  else git clone -q "https://github.com/$R" "$D"
  fi
done
SPEC=$SRC/ngff-spec
NGFF=$SRC/ngff
SKILLS=plugins/ngff/skills
rm -rf "$SKILLS"

# ponytail: releases are hand-listed (add one when ngff-spec cuts a release branch);
# tags of the current dev series are picked up automatically (change the glob for the next series)
for REF in origin/0.4 origin/0.5 origin/0.6 $(git -C "$SPEC" tag -l '0.9.dev*'); do
  V=${REF#origin/}
  OUT=$SKILLS/ngff-${V//./-}
  if [[ $REF == origin/* ]]; then KIND="branch"; NOTE=""
  else KIND="tag"; NOTE="**Development snapshot, not a release.** Use it only when the task targets $V; otherwise prefer the latest released version."
  fi
  mkdir -p "$OUT"
  git -C "$SPEC" archive "$REF" index.md schemas examples | tar -x -C "$OUT"
  mv "$OUT/index.md" "$OUT/spec.md"
  cp templates/validate.py "$OUT/"
  sed "s/__VERSION__/$V/g; s/__SLUG__/${V//./-}/g; s/__REF__/$KIND \`$V\`/; s/__NOTE__/$NOTE/
       s/__SHA__/$(git -C "$SPEC" rev-parse --short "$REF^{commit}")/" templates/SKILL.md > "$OUT/SKILL.md"
done

# RFCs: main text only (rfc/N/index.md), without reviews, comments and responses
OUT=$SKILLS/ngff-rfcs
mkdir -p "$OUT/rfcs"
{
  sed "s/__SHA__/$(git -C "$NGFF" rev-parse --short HEAD)/" templates/rfcs.md
  echo "| RFC | Topic | Status |"
  echo "|---|---|---|"
  for N in $(ls "$NGFF/rfc" | grep -E '^[0-9]+$' | sort -n); do
    F=$NGFF/rfc/$N/index.md
    cp "$F" "$OUT/rfcs/$N.md"
    field() { sed -n "s/^$1: *\"\{0,1\}\([^\"]*\)\"\{0,1\}$/\1/p" "$F" | head -1; }
    echo "| [RFC-$N](rfcs/$N.md) | $(field description) | $(field manual_status) |"
  done
} > "$OUT/SKILL.md"

# Community data from German-BioImaging: one skill per repository, named after it
community() {  # community REPO FILE...: copy FILEs and fill in templates/REPO.md
  local R=$1 OUT=$SKILLS/$1; shift
  mkdir -p "$OUT"
  (cd "$SRC/$R" && cp "$@" "$OLDPWD/$OUT/")
  sed "s/__SHA__/$(git -C "$SRC/$R" rev-parse --short HEAD)/; s/__DATE__/$(git -C "$SRC/$R" log -1 --format=%cs)/" \
    "templates/$R.md" > "$OUT/SKILL.md"
}
community ome-zarr-acknowledgments people.yaml contribs.yaml affiliation_shortener.yaml
community ome-zarr-stories user-stories.tsv config.yaml POTENTIAL_STORIES.md
community ome-zarr-resources dashboard.yml
uv run -q templates/repos_tsv.py "$SRC/ome-zarr-resources/generated.yml" > "$SKILLS/ome-zarr-resources/repos.tsv"
