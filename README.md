# LexGetDigital Skills

LGD's curated, harness-neutral agent skills, following the [Agent Skills](https://agentskills.io) open format.

This repository is the **canonical source**. Every harness projection — `.claude/skills`, `.agents/skills`, and the Claude Code plugin — is a relative symlink or manifest pointing back at `skills/`. Nothing is ever copied into a projection by hand; edit `skills/` and every consumer follows.

## Install

### Script installer (symlinks into your home directory)

```
git clone https://github.com/LexGetDigital/skills ~/src/skills && ~/src/skills/scripts/install.sh
```

`scripts/install.sh` symlinks every `skills/<name>/` into `~/.claude/skills`, `~/.agents/skills`, and `~/.openclaw/skills` (override with a colon-separated `SKILLS_TARGETS`). It is idempotent and never touches entries that are not symlinks into this repo. Update with `git pull` in the checkout — the symlinks point at the repo, so they follow. `--dry-run` prints the actions without changing anything; `--uninstall` removes only symlinks that point into this repo.

### skills.sh (any compatible agent)

```
npx skills add LexGetDigital/skills
```

Works with Claude Code, Cursor, Cline, GitHub Copilot, and other agents in the [skills.sh](https://skills.sh) ecosystem. The installer symlinks (or copies) the skills from `skills/` into your agent's skill directory, so updates are `npx skills update` away.

### Claude Code plugin

```
claude plugin marketplace add LexGetDigital/skills
claude plugin install lgd-skills@lgd-skills
```

The root plugin manifest (`.claude-plugin/plugin.json`) loads the repo-root `skills/` tree directly, so the plugin and the canonical tree can never drift. Restart Claude Code after installation; skills activate automatically when relevant.

## Layers

Skills live at the layer that matches their scope. More specific layers win on name collisions (resolution details vary by harness — verify per harness).

| Layer | Location | Scope |
| --- | --- | --- |
| **org** | `LexGetDigital/skills` (this repo) | Everything any LGD team or repo might need |
| **team** | A team's own skills repo | One team's domain (e.g. `team-infra-skills`) |
| **repo** | `<repo>/.claude/skills/` or `<repo>/.agents/skills/` | One repository's workflows |
| **personal** | `~/.claude/skills/` or `~/.agents/skills/` | One person, one machine |

Promotion path: personal → repo → team → org, through the eval process in [CONTRIBUTING.md](CONTRIBUTING.md).

## Repository structure

```
skills/                     # canonical source of every skill
└── <skill-name>/
    ├── SKILL.md            # frontmatter (name, description) + instructions
    └── SPEC.md             # intent, triggers, evals, known limits
.agents/skills -> ../skills # projection for agents/skills.sh tooling
.claude/skills -> ../skills # projection for Claude Code
.claude-plugin/             # Claude Code marketplace + plugin manifests
vendor/                     # third-party skills, vendored per policy (see vendor/README.md)
scripts/check.sh            # validation + secret scan (runs in CI)
scripts/install.sh          # symlink skills into harness dirs (~/.claude, ~/.agents, ~/.openclaw)
scripts/test-install.sh     # tests for install.sh (run by check.sh)
AGENTS.md                   # contributor rules for agents
CLAUDE.md -> AGENTS.md      # symlink
```

## Available skills

| Skill | Description |
| --- | --- |
| [prove-it-works](skills/prove-it-works/SKILL.md) | Verify claims with runtime evidence against the real artifact, not a green build; report what was verified and what could not be. |
| [code-quality](skills/code-quality/SKILL.md) | One shared quality bar for code authors and reviewers; more specific repo-local guidance takes precedence. |
| [change-review](skills/change-review/SKILL.md) | Review a diff against the code-quality standard with explicit coverage, a test-value rubric, severity levels, and a clear verdict. |
| [pre-work-checks](skills/pre-work-checks/SKILL.md) | Before starting work, look for existing or landed work and batch every open question into a single ask. |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md). Every skill ships a `SPEC.md` with eval cases; `scripts/check.sh` must pass before merge.

## License

Apache-2.0 — see [LICENSE](LICENSE). Copyright Lex Get Digital LLC.
