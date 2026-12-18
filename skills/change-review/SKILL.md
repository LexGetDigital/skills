---
name: change-review
description: Use when asked to review a diff, branch, commit, patch, or pull request. Evaluates the change against the shared code-quality standard, accounts for every dimension (unexamined areas are reported as unexamined, never as clean), judges the value of each new test, and returns severity-ranked findings, verification status, and a clear verdict.
---

# Change Review

## The rule

A review is a claim about what you examined. Silence reads as approval, so account for every dimension: what you found, or that you did not look. Never report an unexamined area as clean.

The standard is the `code-quality` skill (`../code-quality/SKILL.md`), the same bar the author works to. If it is not installed, say so in the review and use its dimensions as listed in the output format below.

## How to review

1. **Establish intent.** Read the description and any linked issue. If you cannot tell what the change is for, that is your first question.
2. **Load the bar.** Read `code-quality` and the repo-local guidance for the touched directories. Local rules win when more specific.
3. **Fix the scope.** Identify the exact base and head, then list the changed files. Note anything you will not examine, such as generated files or an area beyond your expertise.
4. **Read beyond the diff.** Open the callers, contracts, and tests that the changed lines affect. Many defects sit in code the diff did not touch.
5. **Walk every dimension.** Record a status for each one as you go, not from memory at the end.
6. **Judge each new or changed test** with the Test Value rubric.
7. **Try to disprove each finding.** Trace a concrete input or state to a wrong result. If you cannot, drop it or ask it as a question.
8. **Verify what you can.** Run the tests or the changed path when the environment allows and the code is trusted enough to execute. Record what ran and what did not.

Review only. Do not modify the change, post comments, or approve or merge on a hosting service unless you were asked to.

## Test Value rubric

For each new or changed test, ask: **what real defect would make this test fail?** Name one that could plausibly happen. If you can, the test earns its place. If not, or if it also fails when behavior is intact, flag it as one of:

- **Refactor-brittle:** breaks on a harmless restructuring, such as exact call order or an incidental snapshot.
- **Implementation-coupled:** asserts on private state, or on mocks that simply echo the code.
- **Redundant:** every defect it would catch is already caught by another test through the same path.

Recommend the first rung that solves the problem, and say why any lower rung was skipped:

1. **Tighten the assertion.** The scenario is right but the check is vague or incidental; assert the outcome that matters.
2. **Narrow the case.** The test covers too much; reduce it to the behavior it is there to protect.
3. **Move up to the public contract.** The behavior matters but is observed from inside; test it through the interface callers use.
4. **Delete.** No plausible defect remains that only this test would catch. Say what covers the behavior instead, or why nothing needs to.

Also look for the opposite problem: a bug fix with no regression test, or a risky branch with no test at all.

### Do not nitpick

Leave these alone, even when they resemble the patterns above:

- **Cross-system contract pins.** Exact wire formats, field names, or status codes that another system depends on. The rigidity is the point.
- **Sole observable collaborator calls.** When the only effect is an outgoing call (send the email, publish the event), asserting on that call is asserting on behavior.
- **Real IO tests.** Using a real file system, database, or socket is not a flaw merely because a mock would be faster.
- **Distinct branch or boundary cases.** Similar-looking tests that exercise different branches or limits are not duplicates.
- **Small, high-signal tests.** A short test that catches a real defect needs no restyling.

## Severity

- **Blocking:** must be resolved before merge. A demonstrable defect, a security hole, a broken contract, or a violated mandatory repo rule.
- **Non-blocking:** a real improvement the author may decline or defer.
- **Question:** you need an answer to judge. Say what depends on it.

Do not inflate severity to get attention, or soften a defect into a question to be polite. Personal taste is not a finding.

## Output format

```
Verdict: approve | request changes | incomplete
Scope: <base>..<head>, <files examined>; not examined: <files or areas, with reason>

Findings
1. [blocking] path/to/file:42 (correctness): <defect>
   Failure: <input or state -> wrong result>
   Fix: <smallest reasonable change>
2. [question] path/to/file:88 (security): <question, and what depends on it>

Dimensions
- Correctness and edge cases: examined, finding 1
- Conventions: examined, no findings
- Simplicity: examined, no findings
- Naming: examined, no findings
- Comments: not applicable, <reason>
- Tests: examined, no findings
- Security: unexamined, <reason>

Verification
- Ran: <command -> observed result>
- Not run: <what, and why>
```

- Order findings by severity. If there are none, write "No findings" and keep the other sections.
- Every dimension is `examined`, `partly examined`, `unexamined`, or `not applicable`; all but the first need a reason.
- **Approve** when nothing blocks and everything material was examined. Non-blocking findings do not prevent it.
- **Request changes** when at least one blocking finding stands, even if parts are unexamined.
- **Incomplete** when nothing blocks so far, but an unexamined area or open question could change the answer. Say what would settle it.

## Anti-patterns

- "Looks good to me" with no record of what was looked at.
- Saying tests pass because the author said so, without attributing the claim.
- Burying one blocking defect under a dozen style remarks.
- Recommending deletion of a test when a tighter assertion would do.
- Demanding work outside the purpose of the change.
