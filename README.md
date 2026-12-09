# ngff-skills

The [OME-Zarr (OME-NGFF) specification](https://github.com/ome/ngff-spec) packaged as agent skills: one skill per released spec version, each with the full spec text, the JSON schemas, the examples and an offline validator.

## Install (Claude Code)

```
/plugin marketplace add german-bioimaging/ngff-skills
/plugin install ngff@ngff-skills
```

Skills: `/ngff:ngff-0-4`, `/ngff:ngff-0-5`, `/ngff:ngff-0-6`. Claude also loads the matching one on its own when a task involves OME-Zarr metadata.

Without the plugin system (other agents, claude.ai, the API): copy a folder from `plugins/ngff/skills/` into your skills directory, e.g. `~/.claude/skills/`.

## Updating

`plugins/ngff/skills/` is generated; do not edit it by hand. Edit `templates/` and run:

```sh
git clone https://github.com/ome/ngff-spec
./build.sh ngff-spec
```

`.github/workflows/sync.yml` does this weekly, on manual dispatch, and on a `spec-released` `repository_dispatch` event, and commits any change.
To trigger it from ngff-spec's release workflow (needs a token that can write to this repo):

```sh
gh api repos/german-bioimaging/ngff-skills/dispatches -f event_type=spec-released
```

To add a spec version, add it to `VERSIONS` in `build.sh` (versions map to release branches of ome/ngff-spec).

## License

Spec text, schemas and examples are © the OME-NGFF contributors, CC-BY-4.0, as published in ome/ngff-spec.
