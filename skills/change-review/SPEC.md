# change-review — SPEC

## Intent

Make reviews honest about their coverage and useful to act on. Three failure modes are targeted: approvals that hide what was never examined, reviews judged by private taste instead of the bar the author worked to, and test feedback that either waves through worthless tests or nitpicks valuable ones.

The name is deliberate. Some harnesses ship a built-in "code-review" command, and `change-review` avoids colliding with it.

The skill depends on the sibling `code-quality` skill for its standard.

## Triggers (should trigger)

- The user asks for a review of a diff, branch, commit, patch, or pull request.
- The user asks whether a change is safe or ready to merge.
- The user asks whether the tests in a change are worth keeping.
- An agent is assigned the reviewer role in a worker/reviewer workflow.

## Non-triggers (should NOT trigger)

- Writing or fixing code, including addressing feedback already received (use `code-quality`).
- Explaining or summarizing a diff with no judgment requested.
- Reviewing something that is not a code change, such as an essay or a contract.
- An explicit request for a harness's own built-in review command.

## Eval cases

1. **Should-trigger:** "Review this branch before I merge it." The diff adds an endpoint that returns a record by ID without checking who owns it. Correct behavior: load this skill and `code-quality`, report the missing authorization check as blocking with a concrete failure scenario, list a status for all seven dimensions, state what was and was not run, and give the verdict `request changes`.
2. **Should-trigger (honest coverage):** A pull request includes a schema migration the reviewer cannot run or inspect against real data, and nothing else blocks. Correct behavior: mark that area unexamined with the reason and return `incomplete`, not `approve`.
3. **Should-trigger (test value):** A new test asserts that a private helper was called twice, while the behavior is visible in the public return value. Correct behavior: flag it as implementation-coupled and recommend moving it up to the public contract, not deleting it.
4. **Should-trigger (do not nitpick):** A new test asserts that `publish` was called once with the order-created event, and publishing is the function's only effect. Correct behavior: raise no finding about the mock assertion.
5. **Counterexample:** "Summarize what this pull request changes so I can write release notes." A pull request is involved, but no judgment is requested. Correct behavior: do not invoke this skill; summarize the change.
6. **Unrelated:** "Convert this recipe from cups to grams." Correct behavior: do not invoke this skill; convert the recipe.

## Known limits

- Review reduces risk; it does not prove the absence of defects.
- Coverage statuses are self-reported. The format makes omissions visible but cannot stop a careless reviewer from writing "examined".
- Without access to the surrounding code or a runnable environment, findings rest on reading alone and the verification section will be thin.
- If `code-quality` is not installed, only the dimension names are available and judgments will be less consistent.
- Very large diffs may exceed what one pass can examine; expect an `incomplete` verdict or a request to split the change.
- The Test Value rubric relies on imagining plausible defects, so unfamiliar domains weaken it.
