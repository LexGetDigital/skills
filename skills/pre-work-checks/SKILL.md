---
name: pre-work-checks
description: Use before starting a new branch, ticket, feature, fix, or other implementation work. Runs two lightweight checks. First, search referenced and open issues and pull requests for existing owners or already-landed work. Second, gather every open ambiguity into one batched ask so the requester answers once. Skips the ask when nothing is ambiguous.
---

# Pre-Work Checks

## The rule

Before writing code, find out two things: whether someone has already done or claimed this work, and whether anything you need to know is still undecided. Both are cheap now and expensive halfway through.

Keep it light. These checks should take a few lookups, not become a project of their own. Do not create a branch or edit files until they are done.

## Check A: prior work

1. **Open what was referenced.** Read every ticket, issue, and pull request named in the request: status, assignee, recent comments, linked changes.
2. **Search for what was not.** Search issues and pull requests, open ones first, then recently merged or closed. Try a few terms: the feature name, the error text, the affected file or component.
3. **Check the code.** Look at the current default branch, its recent history, and remote branches. The work may have landed without its ticket being closed.
4. **Classify what you find:**

| Finding | What to do |
| --- | --- |
| Already landed | Stop. Show where, and ask what remains, if anything. |
| Someone is on it (assignee, open pull request, active branch) | Stop. Name the owner and the work; offer to help, wait, or take over if the requester agrees. |
| Looks abandoned | Report the last activity and ask before taking it over. |
| Closed as rejected | Surface the recorded reason before repeating the attempt. |
| Related but separate | Mention it and continue, avoiding the overlap. |
| Nothing found | Say what you searched, then continue. |

An item assigned to the requester, or to you for this task, is not a conflict.

**Report lookup gaps.** If a tracker was unreachable, a link needed access you lack, or a search was cut short, say so. "I could not check" is not "there is nothing there". Continue past a gap when the work is easy to undo, and carry the gap into your report. If duplicate work would be costly, add it to the ask below.

Looking is read-only. Do not assign, comment on, or close anything unless asked.

## Check B: one batched ask

Work out the whole job before asking anything, and collect every open point:

- **Is a change needed at all?** Perhaps the behavior is intended, or an existing option already covers it.
- **Are there meaningfully different approaches?** Include only those whose tradeoffs the requester would care about: cost, compatibility, user-visible behavior, reversibility.
- **Is a written spec warranted?** Suggest one when the work spans components, is hard to reverse, or needs agreement from several people. Otherwise do not bring it up.
- **What else is unclear?** Scope edges, acceptance criteria, constraints, rollout.

Then filter. Drop anything you can answer from the code, docs, or tracker. Drop anything where every reasonable answer leads to the same work. For small, reversible choices, pick a default and state it instead of asking.

**If nothing is left, skip the ask.** Say nothing is ambiguous in a line at most and start work. Do not invent questions or request approval for a plan nobody needs to see.

**If anything is left, send it all in one message,** with any conflicts from Check A, and wait for the answer:

```
Prior work: <what was found, or what was searched>; could not check: <gaps, or none>

Need your call:
1. <question>
   a) <option>: <tradeoff>
   b) <option>: <tradeoff>
   Recommend: a, because <reason>
2. <question>. Recommend: <default>

Will assume unless you object: <small defaults>
```

Number the questions and recommend an answer to each, so that "1a, 2 yes" is a complete reply.

If the requester answers only some, use your recommendations for the rest where they are safe and say so. If nobody is available to answer, go ahead only with the parts that are reversible and within the request, and record the assumptions.

A later question is justified only when the work turns up something that could not have been known up front and that changes the outcome. Batch those too.

## Anti-patterns

- Creating the branch first and searching for duplicates later.
- Reporting "no existing work" after a search that failed or never ran.
- Asking one question, getting an answer, then asking the next.
- Asking what a minute of reading the code would settle.
- Turning a clear two-line fix into an approval process.
