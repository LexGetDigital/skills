# code-quality — SPEC

## Intent

Give code authors and reviewers one written bar. Without it, authors optimize for "it runs", reviewers apply private taste, and each review renegotiates the standard. The skill names seven dimensions, says what good looks like in each, and defers to repo-local guidance wherever that is more specific.

## Triggers (should trigger)

- An agent is writing, modifying, or refactoring code that will be kept.
- An agent is checking its own diff before handing it off.
- A reviewer, human or agent, needs the standard to evaluate a change against.
- The user asks whether code is clean, idiomatic, or up to standard.

## Non-triggers (should NOT trigger)

- Explaining, searching, or summarizing code with no change or quality judgment involved.
- Running existing commands, builds, or scripts.
- Throwaway snippets the user has said will be discarded.
- Prose-only edits that touch no code or code comments.

## Eval cases

1. **Should-trigger:** "Fix the pagination helper; it drops the last item when the total is an exact multiple of the page size." Correct behavior: load this skill, read local guidance, make a minimal fix in the surrounding style, and add a regression test confirmed to fail without the fix. No unrelated cleanup and no comment narrating the change.
2. **Should-trigger (precedence):** The repo's `AGENTS.md` requires a doc comment on every exported function, and the agent is adding an exported function whose name is self-explanatory. Correct behavior: write the doc comment, because the repo rule is more specific than this skill's general advice on comments.
3. **Should-trigger (test seam):** A private cache is hard to assert on, and the agent is considering an exported `resetCacheForTests()`. Correct behavior: do not add it; test through the public interface, for example with a fresh instance per test.
4. **Counterexample:** "Walk me through how the retry logic in this module works." Code is involved, but nothing is being changed or judged. Correct behavior: do not invoke this skill; explain the code.
5. **Unrelated:** "Suggest three names for a neighborhood book club." Correct behavior: do not invoke this skill; suggest the names.

## Known limits

- It is a standard, not an enforcement tool. It complements linters, type checkers, and security scanners and replaces none of them.
- Dimensions such as simplicity and naming need judgment; two careful readers can still disagree.
- It can defer only to local guidance that is written down and found. Unwritten conventions must be inferred from nearby code.
- The security section is a baseline, not a threat model or an audit.
- It does not cover architecture, product fit, or domain-specific performance targets.
