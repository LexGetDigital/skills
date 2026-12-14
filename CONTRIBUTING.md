# Contributing

## Every skill needs a SPEC.md with evals

Every new or changed skill ships a sibling `SPEC.md` describing:

- **Intent** — the failure mode or need the skill addresses.
- **Triggers / non-triggers** — when it should and should not activate.
- **Eval cases** — at minimum:
  - 1 **should-trigger** case (scenario where the skill must activate),
  - 1 **counterexample** (a plausible-looking scenario where it must NOT activate),
  - 1 **unrelated** case (clearly out of scope).
- **Known limits** — what the skill cannot guarantee.

A skill without evals is a prompt with no acceptance criteria. Reviewers reject it.

## Promotion process: pin-by-default → eval → canary → promote

1. **Pin-by-default.** New skills start pinned to a specific version/SHA and are opt-in. Nothing auto-updates into anyone's workflow on day one.
2. **Eval.** Run the SPEC eval cases (plus real usage on a real task) and record the results in the PR. Changes to an existing skill re-run its evals.
3. **Canary.** Enable the skill (or change) for one team or one repo first, with a named owner watching for false triggers and misses.
4. **Promote.** Widen to the next layer (repo → team → org) only after the canary is clean. Demote or fix forward otherwise.

## Nothing internal

This repository may contain no internal information:

- No hostnames, Tailscale names, or other infrastructure identifiers.
- No Linear (or other tracker) IDs.
- No customer names.
- No employer references — skills are written harness-neutrally and company-neutrally.
- No secrets of any kind; `scripts/check.sh` scans for common token patterns and fails on hits.

If a skill needs examples, invent neutral ones.

## Mechanical checks

Before every push or PR, run:

```
./scripts/check.sh
```

It validates skill frontmatter (`name` + `description`, name matches directory), presence of `SPEC.md` for every skill, and that the projection symlinks (`CLAUDE.md`, `.agents/skills`, `.claude/skills`) resolve. CI runs the same script on every push and pull request via `.github/workflows/check.yml`.

## Branch protection

`main` is protected by a ruleset: no deletions, no force pushes, changes land only through a pull request with **1 approving review** (stale approvals are dismissed on new pushes), and the **`check`** status must pass. Nobody bypasses it, bots included. The author of a PR cannot approve it, so worker and reviewer must be different identities.

CI job names `check` and `gitleaks` are required status checks; renaming a job requires updating the ruleset first, otherwise PRs block on "Expected — waiting".
