---
name: ome-zarr-acknowledgments
description: People and institutions that have contributed to OME-Zarr / OME-NGFF, with affiliations, ORCIDs, GitHub handles and their roles in RFCs and repositories. Use when asked who worked on OME-Zarr or an RFC, which institutions are involved, or when preparing an OME-Zarr acknowledgments, author or contributor list.
---

# OME-Zarr acknowledgments

Copied from [German-BioImaging/ome-zarr-acknowledgments](https://github.com/German-BioImaging/ome-zarr-acknowledgments), commit `1088887` (2026-11-20). The [published page](https://german-bioimaging.github.io/ome-zarr-acknowledgments/) is built from the same data.

- `people.yaml`: the curated list, and the one to use for names. Each person has `name` and, where known, `affiliations`, `orcid`, `github`, `alt_names` and `based_in`.
- `contribs.yaml`: extracted by scripts from other sources. `rfcs.<rfcN>` lists people by role (author, reviewer, endorser, ...), `repos.<owner/name>` lists repository contributors, and `ngff_spec_author` lists the spec's authors. It can lag behind: check `last_updated` in the file, and use the `ngff-rfcs` skill for the current authors of an RFC.
- `affiliation_shortener.yaml`: maps `full_name` of an affiliation to `short_name`, `country_code` and `homepage`.

The same person can be spelled differently across files; match on `alt_names`, `github` or `orcid` before treating two names as two people.
Never guess a missing ORCID, affiliation or handle: say it is not listed. The list is curated by hand and may be incomplete.
To add or correct someone, open an issue or pull request in the source repository.
