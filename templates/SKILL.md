---
name: ngff-__SLUG__
description: OME-Zarr (OME-NGFF) __VERSION__ specification with its JSON schemas and examples. Use when reading, writing, reviewing or validating OME-Zarr __VERSION__ metadata (multiscales, axes, coordinateTransformations, labels, HCS plate/well, bioformats2raw layout).
---

# OME-Zarr __VERSION__

Generated from [ome/ngff-spec](https://github.com/ome/ngff-spec) __REF__, commit `__SHA__`.
The files here are authoritative; do not rely on memory of the spec.
__NOTE__

- `spec.md`: the full specification text. MUST/SHOULD/MAY follow RFC 2119. Read the relevant section before writing or judging metadata.
- `schemas/*.schema`: JSON Schemas (draft 2020-12). `strict_*` variants, where present, also enforce SHOULDs.
- `examples/<kind>/*.json`: metadata examples, included by `spec.md`. `.config.json` in each folder names the schema they target. Some carry `//` comments for illustration; real metadata MUST NOT.

Which version a store uses: 0.4 is Zarr v2: metadata in `.zattrs`, `version` inside each object (`multiscales[]`, `plate`, `well`, ...).
0.5 and later are Zarr v3, with metadata under `attributes.ome` in `zarr.json` and `attributes.ome.version`.
If the store's version differs from __VERSION__, use the matching `ngff-*` skill instead.

## Validate

Run `validate.py` from this skill's directory. It works offline: cross-schema `$ref`s resolve to the local files.

```sh
uv run --with jsonschema <this-skill-dir>/validate.py image path/to/zarr.json
```

The first argument is a schema name from `schemas/` without the extension (`image`, `strict_image`, `label`, `plate`, `well`, ...).
Files may be a `zarr.json`, a `.zattrs` or a bare attributes object.
Schemas cannot express every rule (e.g. array shapes, paths existing); check those against `spec.md`.

Spec text, schemas and examples: © the OME-NGFF contributors, CC-BY-4.0.
