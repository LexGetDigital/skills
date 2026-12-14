# AGENTS.md — contributor rules for agents

Rules for any agent (Claude Code, Codex, or other harness) working in this repository. `CLAUDE.md` is a symlink to this file; edit `AGENTS.md` only.

## Canonical source

- `skills/` is the only canonical source. `.claude/skills` and `.agents/skills` are relative symlinks to `../skills`; the Claude Code plugin loads repo-root `skills/` via `.claude-plugin/`.
- Never edit a projection directly, never replace a symlink with a real directory or copies, and never add harness-specific content inside `skills/`.

## Skill format

- One directory per skill: `skills/<name>/`. `<name>` is lowercase alphanumeric with hyphens, ≤ 64 chars.
- `skills/<name>/SKILL.md` requires YAML frontmatter with at least `name` (must match the directory name) and `description` (≤ 1024 chars, includes trigger keywords). Keep `SKILL.md` under 500 lines; move detail to reference files in the same directory.
- Every skill ships a sibling `SPEC.md`: intent, triggers, non-triggers, eval cases (≥ 1 should-trigger, ≥ 1 counterexample, ≥ 1 unrelated), and known limits. See `CONTRIBUTING.md`.
- The starter skill `skills/prove-it-works/` is the reference example — match its shape and tone.

## Hygiene

- Nothing internal: no hostnames, Tailscale names, Linear IDs, customer names, or employer references. No secrets, ever. `scripts/check.sh` runs a secret scan and fails on hits.
- Third-party skills are vendored only per `vendor/README.md`: recorded upstream commit SHA, upstream LICENSE, attribution, upstream changes as reviewed PRs.

## Workflow

1. Make the change in `skills/` (or the appropriate layer per README).
2. Run `./scripts/check.sh` — it must pass with zero failures.
3. Commit small, imperative, one logical change per commit. Never commit directly to `main`; use a branch and a pull request.
