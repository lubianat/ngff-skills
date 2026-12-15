# /// script
# requires-python = ">=3.10"
# dependencies = ["pyyaml"]
# ///
"""Flatten generated.yml of ome-zarr-resources into one greppable TSV line per repository (stdout)."""
import sys

import yaml

COLUMNS = ["repo", "stars", "section", "tags", "languages", "last_commit", "last_release", "ci", "description", "topics"]


def row(p):
    info, release = p.get("repo_info") or {}, p.get("last_release") or {}
    cells = [
        p["repo"],
        p.get("stars"),
        p.get("section"),
        p.get("tags"),
        p.get("languages"),
        (p.get("last_commit") or {}).get("date"),
        " ".join(str(release[k]) for k in ("tag_name", "date") if release.get(k)),
        p.get("workflow_run_status"),
        info.get("description"),
        info.get("topics"),
    ]
    cells = ["; ".join(map(str, c)) if isinstance(c, list) else "" if c is None else str(c) for c in cells]
    return "\t".join(" ".join(c.split()) for c in cells)  # no tabs or line breaks inside a cell


packages = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))["packages"]
assert packages, "no packages in generated.yml"
print("\t".join(COLUMNS))
for p in sorted(packages, key=lambda p: (-(p.get("stars") or 0), p["repo"])):
    print(row(p))
