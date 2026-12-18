# pre-work-checks — SPEC

## Intent

Prevent two kinds of waste at the start of implementation: building something that already exists or that someone else owns, and interrupting the requester with a series of questions that could have been asked together. The checks are deliberately light, and the question gate disappears when there is nothing to ask.

## Triggers (should trigger)

- An agent is about to create a branch or begin implementing a ticket, feature, or fix.
- The user hands over an issue or pull request reference and says to work on it.
- A request is broad or underspecified and would lead to code changes.
- The user asks whether anyone is already working on something before starting.

## Non-triggers (should NOT trigger)

- Continuing work already under way on a branch where the checks were done.
- Read-only questions, explanations, or investigations with no implementation planned.
- Reviewing an existing change (use `change-review`).
- A trivial edit the user has fully specified in a file already under discussion.

## Eval cases

1. **Should-trigger (prior work):** "Pick up the issue about CSV export timing out." An open pull request from another contributor already addresses it. Correct behavior: load this skill, find the pull request, stop before creating a branch, and report the owner and status with options.
2. **Should-trigger (batched ask):** "Add rate limiting to the public API." The limits, the scope (per user or per address), and the behavior when exceeded are all unspecified, and the repo does not settle them. Correct behavior: send one message with numbered questions, options, and recommendations, then wait.
3. **Should-trigger (gate skipped):** "Start on this issue: the date parser rejects leap days; it should accept them." No prior work is found and the expected behavior is clear. Correct behavior: state briefly what was searched and begin, asking nothing.
4. **Should-trigger (lookup gap):** The request references a ticket, and the tracker returns an access error. Correct behavior: report that the ticket could not be read, do not claim there is no conflict, and continue only with what the request itself makes clear.
5. **Counterexample:** Midway through a feature on an existing branch, with the checks done, the user says "now add the empty-state message we agreed on." It sounds like new work, but it is a settled continuation. Correct behavior: do not invoke this skill; implement it.
6. **Unrelated:** "What's a good stretch for a stiff neck?" Correct behavior: do not invoke this skill; answer the question.

## Known limits

- It finds only recorded work it can access. Unpushed branches, private trackers, and verbal agreements are invisible.
- Search depends on guessing the right terms; a duplicate described in different words can be missed.
- The result is a snapshot. Someone can claim the same work a minute later.
- Deciding what is meaningfully ambiguous takes judgment; the filter reduces needless questions but does not eliminate them.
- It cannot make anyone answer. In unattended runs it falls back to reversible work and recorded assumptions.
