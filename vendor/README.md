# vendor/

Third-party skills and agents vendored into this repository. **Policy only for now — no vendored code yet.**

## Why vendor

We copy skills in rather than depending on external sources at runtime:

- **Consistency** — everyone runs the same reviewed version.
- **Reliability** — no upstream repo can change, break, or disappear under us.
- **Customization** — vendored skills can be adapted to LGD conventions, with diffs kept reviewable.

## Rules

1. **Record the pin.** Each vendored item is copied at a specific upstream commit SHA, recorded in `vendor/VENDORED.md` (repo, path, commit SHA, date, license). The SHA is the truth; the directory is a snapshot of it.
2. **License + attribution.** Every vendored item keeps its upstream LICENSE file in its directory, plus an attribution header naming the original author and source URL. MIT-licensed items must retain the full MIT text.
3. **Upstream changes arrive as reviewed PRs.** When we want an upstream update (or an upstream fix for something we changed), open a PR against this repo that re-vendors at the new SHA and updates `VENDORED.md`. No silent drift: the directory must always match a recorded SHA, modulo our documented local patches, which are listed in the attribution header.
4. **Nothing internal.** Vendored trees are scrubbed of any LGD-internal content before merging (same rules as CONTRIBUTING.md).

## Planned first vendors

| Source | License | Status |
| --- | --- | --- |
| [pstack](https://github.com/poteto/pstack) (poteto) | MIT | planned — vendor at recorded SHA |
| [mattpocock/skills](https://github.com/mattpocock/skills) | MIT | planned — vendor at recorded SHA |

Both are MIT-licensed; the license texts will land alongside the first vendored copies.
