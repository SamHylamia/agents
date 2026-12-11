---
name: review-response
description: Address reviewer comments on a pull request. Evaluate each thread, then fix it, answer it or push back, and draft the replies. Use when asked to check, fix, answer or resolve PR review comments.
---

# Review response

Work through a pull request's review comments with me.
Read and answer threads with an MCP server, `gh` for GitHub or `bkt` for Bitbucket.

Read each unresolved thread at the commit the reviewer saw, not in the working tree.
Check the reviewer's claims against the code before you agree, because a reviewer can be wrong.

Propose one of these for each thread:

- Fix it as asked.
- Fix it differently, with a one-line reason for the reply.
- Answer it, when the code is right and the reviewer needs an explanation.
- Push back, with the concrete reason.
- Leave it to me, when the fix would widen the pull request's scope or the right call is unclear.

Present each thread as a short block, so I can judge it without opening the pull request.
Give the location, the comment in one line, and the few lines of code it points at.
End the block with your proposal and a one-line reason.

Discuss the proposals with me, then make the edits we agree on.
Draft the replies and show them to me before you post them.
Keep each reply to one or two plain sentences, and promise no follow-up work.
When you keep something as it is, name the rule or fact it follows.
Don't reply to a thread you fixed as asked, just resolve it.
Put anything worth tracking outside the change in my private notes, not in a reply.

Push only when I say so.
After the push, post the replies and resolve the threads you fixed or answered.
Leave threads that push back open for the reviewer.
