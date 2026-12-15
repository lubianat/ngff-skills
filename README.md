# ngff-skills

The [OME-Zarr (OME-NGFF) specification](https://github.com/ome/ngff-spec) packaged as agent skills: one skill per spec version (releases and 0.9 development tags), each with the full spec text, the JSON schemas, the examples and an offline validator, plus one skill with the main text of the [RFCs](https://github.com/ome/ngff/tree/main/rfc) and three with community data: [user stories](https://github.com/German-BioImaging/ome-zarr-stories), [software](https://github.com/German-BioImaging/ome-zarr-resources) and [contributors](https://github.com/German-BioImaging/ome-zarr-acknowledgments).

## How to use

A *skill* is a folder of instructions and reference files that Claude reads when a task needs it.
With these skills installed, Claude works from the actual OME-Zarr spec text and JSON schemas instead of from memory.

### 1. Install

Start Claude Code (`claude` in a terminal) and type these two commands in the prompt, one at a time:

```
/plugin marketplace add lubianat/ngff-skills
/plugin install ngff@ngff-skills
```

The first tells Claude Code where to find the plugin; the second installs it.
Then quit Claude Code (`/exit`) and start it again so the skills load.

To check, type `/ngff` in the prompt: the list of suggestions should show the skills below.

| Skill | Contents |
|---|---|
| `/ngff:ngff-0-4` | OME-Zarr 0.4 (Zarr v2, metadata in `.zattrs`) |
| `/ngff:ngff-0-5` | OME-Zarr 0.5 (Zarr v3, metadata in `zarr.json`) |
| `/ngff:ngff-0-6` | OME-Zarr 0.6 (adds coordinate systems and transformations) |
| `/ngff:ngff-0-9-dev1`, `/ngff:ngff-0-9-dev2` | Development snapshots of the next version; not releases |
| `/ngff:ngff-rfcs` | The RFCs behind the spec: proposals, rationale and status |
| `/ngff:ome-zarr-stories` | User stories: what people need from OME-Zarr and how well each version supports it |
| `/ngff:ome-zarr-resources` | Software that works with or mentions OME-Zarr, with activity and releases |
| `/ngff:ome-zarr-acknowledgments` | People and institutions that have contributed to OME-Zarr |

### 2. Ask

You don't have to name a skill. Ask about OME-Zarr as you normally would and Claude loads the matching skill by itself, for example:

```
Is the metadata in data/cells.ome.zarr valid OME-Zarr? Check it against the schemas.
Write the zarr.json for a 3D image with axes c, z, y, x, 0.5 µm pixels in z and 0.1 µm in y and x, OME-Zarr 0.5.
What changed in multiscales between 0.4 and 0.5?
What is the status of the zipped OME-Zarr RFC, and what does it propose?
Can OME-Zarr store a timestamp for each frame? Are there user stories about it?
Which OME-Zarr converters had a release this year?
Who reviewed RFC-5?
```

Say which version you mean ("OME-Zarr 0.5") when you write new metadata.
When you point Claude at existing data, it reads the version from the metadata.

To force a skill, start your message with its name, followed by your request:

```
/ngff:ngff-0-5 review the attributes in my_image.zarr/zarr.json
```

### 3. Validate

Each spec skill has a `validate.py` that checks metadata against that version's JSON schemas, offline.
Ask Claude to validate and it runs it for you; it needs [uv](https://docs.astral.sh/uv/) installed (or Python with the `jsonschema` package).
The schemas cannot catch every rule in the spec (for example, that the arrays a path points to exist), so Claude also checks the spec text.

### Keep it up to date

The skills are regenerated from their source repositories every week. To get the latest, run in a terminal (outside Claude Code), then restart Claude Code:

```sh
claude plugin marketplace update ngff-skills
claude plugin update ngff@ngff-skills
```

To remove it: `claude plugin uninstall ngff@ngff-skills`.

### Without the plugin system

For other agents, claude.ai or the API, copy a folder from `plugins/ngff/skills/` into your skills directory (for Claude Code without the plugin: `~/.claude/skills/`).

## Updating

`plugins/ngff/skills/` is generated; do not edit it by hand. Edit `templates/` and run the build, which clones the source repositories itself (needs git and [uv](https://docs.astral.sh/uv/)):

```sh
./build.sh
```

`.github/workflows/sync.yml` does this weekly, on manual dispatch, and on a `spec-released` `repository_dispatch` event, and commits any change.
To trigger it from ngff-spec's release workflow (needs a token that can write to this repo):

```sh
gh api repos/lubianat/ngff-skills/dispatches -f event_type=spec-released
```

Released versions are the release branches of ome/ngff-spec listed in `build.sh`; add one there when a version is released.
Tags of the 0.9 development series (`0.9.dev*`) are picked up automatically; change the tag glob in `build.sh` for the next series.

## License

Spec text, schemas and examples are © the OME-NGFF contributors, CC-BY-4.0, as published in ome/ngff-spec.
RFC texts are © their authors, as published in ome/ngff.
User stories, software list and contributor list come from the German-BioImaging repositories linked above, which do not state a license yet.
