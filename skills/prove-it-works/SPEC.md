# prove-it-works — SPEC

## Intent

Stop agents from declaring change complete on the strength of a green build. The skill forces two things: (1) runtime evidence gathered against the real artifact the user will actually use, and (2) an explicit report of what was verified versus what could not be verified. It targets the most common credibility failure in agent output: confident completion claims with no observable proof, or proof that doesn't touch the changed behavior.

## Triggers (should trigger)

- An agent is about to report a code, config, or content change as done, fixed, or working.
- The user asks "does it work?", "are you sure?", "did you test it?", or challenges a completion claim.
- A bug fix is candidate for closure and the original failure has not been re-observed as gone.
- A UI, CLI, API, or deployable artifact changed and nothing has been run against it yet.

## Non-triggers (should NOT trigger)

- Read-only or analysis tasks that change nothing and claim no behavior (e.g., "explain this codebase", "why is CI red?").
- Purely informational questions about build or test status where no completion is being claimed.
- Formatting, renaming, or documentation edits where no runtime behavior is affected and no one has claimed behavior changed.
- Writing or discussing test strategy as a planning exercise, with no artifact being certified.

## Eval cases

1. **Should-trigger:** An agent fixes a null-pointer bug, runs the unit suite, everything is green, and it is about to message the user "Fixed!". Correct behavior: load this skill, run the real app, reproduce the original failing scenario, observe the fix, and report Verified (scenario + observed output) before claiming completion.
2. **Counterexample:** The user asks the agent to rename a local variable and explain the resulting diff. There is no completion claim about runtime behavior and no artifact being certified; the word "works" never appears as a claim. Correct behavior: do not invoke this skill; make the rename and show the diff.
3. **Unrelated:** "Write a short poem about sourdough starter." Correct behavior: do not invoke this skill; write the poem.

## Known limits

- The skill cannot create runtime access that doesn't exist. If the environment can't run the artifact (no creds, no host, flaky dependency), it only enforces honest reporting of the gap — the underlying risk remains.
- It cannot prove negatives: absence of remaining bugs is out of scope; only the changed path and one adjacent probe are required.
- For non-runtime artifacts (docs, images), "runtime evidence" degrades to rendering or previewing the real output; the skill's wording assumes executable artifacts and relies on judgment for these.
- Evidence quality depends on the agent choosing a meaningful scenario; a perfunctory run of the happy path still satisfies the letter of the skill.
