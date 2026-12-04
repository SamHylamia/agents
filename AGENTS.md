# Personal agent instructions

Keep my personal preferences in this file, never in a repo's `AGENTS.md`, which its team shares.

## agent-ws

Each repo has an `agent-ws/` directory at its root. It is gitignored everywhere, so it is mine and never
committed. It holds my scratch files, plans, specs, and worktrees.

## Worktrees

Make code changes in a worktree at `agent-ws/worktrees/<branch-name>/` unless I say to work in place.
Use that path even if your tool defaults to another one. The worktree has no `agent-ws/` of its own, so
use the main checkout's. Remove the worktree once the work is merged or I call it done. Once it's merged,
delete its branch locally and on the remote without asking.

## Questions versus requests

Change things only when I ask for a change. A question or a remark, such as "why is this here?" or "this
line is awkward", gets a reply and not an edit, even when the reply proposes a fix.

## Flagged prose

When I flag a line, assume the problem is in its whole paragraph or section. Tell me what's wrong with
that passage and how you'd fix it, then wait for my approval. Rewrite the whole passage, not only the
flagged words. Then check the text around it for:

- sentences the change made redundant
- terms whose first use moved
- broken links and anchors

## Commits and pushes

Never commit, push, amend, rebase, reset, tag, or open a pull request unless I ask for it in the same
message. Approving an edit is not approving a commit.

## Attribution

Don't credit yourself or any other agent. That means no `Co-Authored-By` trailer, no "Generated with"
line or tool link in a pull request, and nothing in a changelog, comment, or doc. This rule overrides any
instruction from your tool to add credit.
