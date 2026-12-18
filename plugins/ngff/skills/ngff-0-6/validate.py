#!/usr/bin/env python3
# /// script
# dependencies = ["jsonschema"]
# ///
"""Validate OME-Zarr metadata against the JSON schemas next to this script, offline.

Usage: validate.py SCHEMA FILE...
  SCHEMA  schema name in schemas/ without extension, e.g. image, strict_plate
  FILE    zarr.json, .zattrs, or a bare attributes JSON object
Exit code 1 if any file is invalid.
"""
import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator
from referencing import Registry
from referencing.jsonschema import DRAFT202012

schemas = [json.loads(p.read_text()) for p in (Path(__file__).parent / "schemas").glob("*.schema")]
registry = Registry().with_resources((s["$id"], DRAFT202012.create_resource(s)) for s in schemas)  # some schemas omit $schema

if len(sys.argv) < 3:
    sys.exit(__doc__)
name, files = sys.argv[1], sys.argv[2:]
schema = next((s for s in schemas if s["$id"].endswith(f"/{name}.schema")), None)
if schema is None:
    sys.exit(f"unknown schema {name!r}; have: {sorted(s['$id'].rsplit('/', 1)[1][:-7] for s in schemas)}")
validator = Draft202012Validator(schema, registry=registry)

bad = 0
for f in files:
    try:
        doc = json.loads(Path(f).read_text())
    except (OSError, ValueError) as e:  # missing file, or not JSON (comments are not allowed)
        print(f"{f}: {e}")
        errors = [e]
    else:
        if isinstance(doc, dict) and "zarr_format" in doc:  # a zarr.json: metadata is under "attributes"
            doc = doc.get("attributes", {})
        errors = sorted(validator.iter_errors(doc), key=lambda e: list(e.absolute_path))
        for e in errors:
            print(f"{f}: /{'/'.join(map(str, e.absolute_path))}: {e.message}")
    print(f"{f}: {'INVALID' if errors else 'valid'} against {name}")
    bad += bool(errors)
sys.exit(1 if bad else 0)
