---
name: code-quality
description: Use when writing, modifying, refactoring, or reviewing code. Defines one shared quality bar for authors and reviewers, covering correctness and edge cases, conventions, simplicity, naming, comments, behavior-focused tests, and security. More specific repo-local guidance (AGENTS.md, CLAUDE.md, directory docs) takes precedence.
---

# Code Quality

## The rule

Authors and reviewers use the same bar. An author who meets this standard should not be surprised in review, and a reviewer who wants something this standard does not ask for is stating a preference, not a defect.

## Precedence

1. **Read local guidance first.** Check `AGENTS.md`, `CLAUDE.md`, contributor docs, and any docs in the directories you are touching.
2. **The more specific rule wins.** Directory docs beat repo docs; repo docs beat this file. This file fills in whatever they leave unsaid.
3. **Name real conflicts.** If local guidance would cause a correctness or security defect, do not follow it or override it silently. Raise it with whoever owns the decision.

## The dimensions

### 1. Correctness and edge cases

- The change does what was asked, including the parts of the request that are easy to miss.
- Consider the inputs that apply: empty, missing, zero, maximum, duplicate, malformed, out of order.
- Failures are handled or propagated on purpose. An error swallowed without a reason is a defect.
- Where state is shared, consider concurrent callers, retries, and partial completion.
- When a contract changes, its existing callers and stored data still work or are migrated.

### 2. Conventions

- Match the surrounding code: layout, error handling, logging, formatting, test style.
- Use the language's normal idioms and the helpers and dependencies the repo already has.
- If a convention is bad, change it in its own proposal. Do not introduce a second one in passing.

### 3. Simplicity

- Choose the least machinery that solves the problem in front of you.
- Leave no dead code: unreachable branches, unused parameters, commented-out blocks, leftover debugging.
- Do not abstract speculatively. A hook, option, or interface needs a use today, not an imagined one.
- Keep the diff to its purpose. Unrelated cleanup belongs in a separate change.

### 4. Naming

- A name says what the thing is or does, in the vocabulary the codebase already uses.
- Include units or state when a reader could guess wrong: `timeout_ms`, `is_expired`.
- If behavior changed, the name still tells the truth.

### 5. Comments

- Explain **why**: a constraint, a non-obvious tradeoff, a workaround and when it can go.
- Do not restate the code. If a comment is needed to say *what* happens, try a clearer name or structure first.
- Write for someone who has only the file. "As discussed", "the new approach", and "fixes the review comment" mean nothing without the pull request.
- Update or remove comments the change has made false.

| Low signal | High signal |
| --- | --- |
| `# retry three times` | `# The upstream drops the first request after idling, so one failure is not an outage.` |
| `# changed to use a set per review` | `# Input can hold millions of duplicates; a list made this quadratic.` |

### 6. Tests

- Test behavior a caller can observe, not the steps taken to produce it.
- A bug fix comes with a regression test that fails without the fix. Confirm that it does. If a test is impractical, say why.
- Cover the branches and boundaries where a mistake is likely. Coverage percentage is not the goal.
- Do not add test-only seams to production code: no `if testing` branches, no exports or setters that only tests use. Drive the code through its real interface. Injecting a dependency is fine when the production design benefits from it.
- Tests are deterministic and do not depend on run order.

### 7. Security

- Validate untrusted input where it enters, and encode or parameterize it where it is used (queries, shell commands, markup, file paths).
- Check authentication and authorization on the server side for every new path to data or actions, including access to *this particular* object.
- Keep secrets out of source, fixtures, logs, and error messages.
- Grant the least privilege that works, and justify each new dependency.

## How to use it

- **As an author:** read local guidance before writing. Before handing off, read your own diff once per dimension and fix what you find. Disclose anything you knowingly left short.
- **As a reviewer:** judge the diff against these same dimensions and tie each finding to one of them or to a local rule.

Apply the bar in proportion. A one-line fix gets a quick pass over every dimension, not a ceremony. A dimension can be not applicable, but decide that; do not forget it.

## Anti-patterns

- Holding others' code to a rule you did not apply to your own.
- Citing this file against an explicit repo convention.
- Padding a small change with abstractions, options, or comments to make it look thorough.
- Treating a passing linter as proof that all seven dimensions are met.
