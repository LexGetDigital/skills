---
name: prove-it-works
description: Use before claiming any change works — a fix, feature, refactor, or config change. Verify with runtime evidence against the real artifact (run it, exercise the changed path, observe actual behavior), not a green build or passing tests alone. Then report exactly what was verified, how, and what could not be verified.
---

# Prove It Works

## The rule

A green build is not evidence that a change works. It is evidence that the change compiles and that the tests you have were green. Those are different claims. Before you tell anyone — user, reviewer, or ticket — that something works, produce runtime evidence against the real artifact.

## How to prove it

1. **Identify the real artifact.** The thing the user actually runs: the built binary, the deployed page, the CLI command, the service endpoint — not a mock, not a unit test double, not "it should work."
2. **Exercise the changed path at runtime.** Run the artifact and drive it through the exact scenario the change affects. For a bug fix, reproduce the original failure first if you can, then show it no longer happens.
3. **Capture the evidence.** Keep the command you ran and the output or behavior you observed. Paste real output, screenshots, or logs — not paraphrases.
4. **Try to break it.** Probe one adjacent case: an edge, an error path, or the counterexample from the original bug. A change that survives its own failure mode is more credible than one that only survives the happy path.
5. **Be honest about gaps.** If you could not run the real thing (no environment, no credentials, flaky dependency), say so explicitly instead of implying coverage you did not have.

## What to report

Structure completion reports as:

- **Verified:** what you confirmed works, with the evidence (command + observed result).
- **Not verified:** what you could not confirm and why. At minimum, call out anything assumed rather than observed.

## Anti-patterns

- "Tests pass, so it's fixed" — when no test exercises the real artifact or the original failure.
- Claiming a UI change works without loading the UI.
- Quoting build success as proof of behavior.
- Silent substitution: testing a staging copy, a mock, or a refactor and reporting it as the real thing.
- Reporting "done" with no evidence section at all.
