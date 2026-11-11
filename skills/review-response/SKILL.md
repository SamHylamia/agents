---
name: review-response
description: Address reviewer comments on a pull request - triage each thread, fix or push back, draft replies, and resolve threads. Works for code and documentation. Use when asked to check, fix, answer or resolve PR review comments.
---

# Review response

Work through a pull request's review comments with me in the loop.
I decide what changes; you check facts, propose, edit, and draft replies.

Use the host's CLI for the pull request: `bkt` for Bitbucket, `gh` for GitHub.
Check its help for how to list, reply to and resolve comment threads.

## 1. Collect

List the unresolved threads with their IDs and the file and line each one sits on.

Line numbers refer to the commit the reviewer saw.
Read the commented text at that commit (`git show origin/<branch>:<path>`), not the working tree.

## 2. Triage

Before proposing anything, check every factual claim, the reviewer's and the PR's, against the code or config.
Cite `file:line`. A reviewer can be wrong; so can the change.
For code, confirm a reported defect in the code before you propose a fix.

Run each proposed change through four questions:

1. Does it fix a real problem or improve the result, without growing the change?
2. Does it break the repo's rules: the coding standard, the design, the writing rules?
3. Does it push past the PR's scope or the document's boundary,
   such as a refactor or a topic that belongs in another change?
4. If it adds a gap, an open point or a fix, is it a defect, or a preference?

Sort each comment into one of:

- **Fix as asked.**
- **Fix differently**, with a one-line reason for the reply.
- **Push back**, with the concrete reason.
- **Your decision**: anything that widens scope, adds a gap, or where a question above has no clear answer.

Present this as a short list or table, then stop and wait.
Don't edit until I've decided.
When I lose track, restate the comment and the text or code it questions.

## 3. Edit

- Change only what was agreed. Don't jam content in: if an addition doesn't fit, restructure.
- For a behavior change, add or adjust a test that covers it.
- Validate the narrowest way first (the changed unit's build, tests and lint, or the doc checks),
  then the repo's full checks before committing.
- Commit and push only when I say so in that message. That includes amends and rebases.
- Stacked branches: make each change on the branch that owns it.
  Use a worktree when the main checkout holds other work.
  Rebase the branch above with `git rebase --onto <new base> <old base>`.
- A file with unrelated uncommitted work: stage only the agreed hunk
  (build the file from `HEAD` plus the change, `git hash-object -w`, `git update-index --cacheinfo`),
  or set the unrelated diff aside as a patch and reapply it with `git apply -3`.
- Run a force push as its own command, never chained with others.

## 4. Reply

Draft the replies and show them before posting.

- Don't reply to a comment that was fixed as asked. Resolve it.
- One or two sentences. Plain words.
- No promises: no "will", no follow-up tickets, no planned work or analysis.
- When keeping something as it is, say why: name the rule or fact it follows.
- When pushing back, give the concrete consequence, not a principle.
- Things worth tracking that don't go in the change go to my private notes, not into a reply.

Post the replies, then resolve:

- Resolve threads that were fixed or answered, once the fix is pushed.
- Leave open threads that push back or ask the reviewer a question; the reviewer closes those.
- Report which threads stay open and why.
