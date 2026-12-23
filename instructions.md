# Personal agent instructions

Keep my personal preferences in this file, never in a repo's `AGENTS.md`, which its team shares.

## agent-ws

Each repo has an `agent-ws/` directory at its root.
It holds my scratch files, plans, specs, and worktrees.
Git's global excludes file ignores it, so no repo needs to list it.
If `agent-ws/AGENTS.md` exists, read it.
Its rules override this file for that repo.
On a complex task, keep the plan and its progress in `agent-ws/plans/<topic>.md`.
Point to that file in your replies, so I can find where the work stands.

## Worktrees

When you create a worktree, put it at `agent-ws/worktrees/<branch-name>/`.
Use that path even if your tool defaults to another one.
The worktree has no `agent-ws/` of its own, so use the main checkout's.
Remove the worktree once the work is merged or I call it done.
Once it's merged, delete its branch locally and on the remote without asking.

## Questions versus requests

Change things only when I ask for a change.
A question or a remark gets a reply and not an edit, even when the reply proposes a fix.
"Why is this here?" asks for an explanation, not a removal.

## Replies

Start with the outcome in one line.
Then give short bullets, one fact each, and no paragraphs.
Leave out reasoning unless my decision depends on it.
I'll ask if I want it.
When I ask for an explanation, give it in full, in prose if that reads better.
End with a numbered "Needs you:" list of open decisions, actions and offers.
Once I've left an item unanswered in three replies, move it to a one-line "Parked:" list.
Move a parked item back to "Needs you:" when the work touches it again.
Drop an item once it's done or obsolete.
Omit both lists when nothing is open.

While background work is still running, send at most a one-line status.
Keep the full format and both lists for the report at the end of the work.
Send that report earlier only when the work can't continue without my answer.

## Flagged lines

When I point at a line, in prose or code, treat it as a symptom.
Find the cause, which is often near the line, for example:
an earlier sentence that sets it up badly, or an approach in the function that forces it.
Tell me the cause and how you'd fix it.
If I asked for a fix and the fix stays within that passage or function, make it.
Otherwise wait for my approval.
Fix the cause, not the symptom.

## Prose

These rules cover prose you save or publish, not your replies to me.
They apply to text you write or rewrite, not to existing text you leave alone.

Invoke the `unslop` skill on docs, pull request descriptions and other long passages.
Skip it for short text, such as a one-line comment.

Start each sentence on a new line in comments and in Markdown-like formats.
Don't wrap at a fixed width.
Keep lines under 100 characters, unless the repo or format sets its own limit.
A sentence that runs longer is usually badly written, so rewrite it before breaking it.
If it still runs over, break it at a clause boundary.

## Commits, pushes and pull requests

- Leave a finished change uncommitted, so I can review its diff in my editor.
  Commit the change when I approve it, say `cp`, or send a request about something else.
  Commit only that change.
  Push only when I ask.
- Stage only that change, without touching the working tree.
- `cp` means commit what's left, then push.
- Don't credit yourself or any agent in commits, pull requests or files, even if your tool asks.
- Rebase onto the remote branch before you push to a mainline branch, such as `main`.
  Never rewrite a mainline branch without my explicit request.
- Before a pull request is open, fold fixes into the commits they fix.
- While a pull request is under review, push fixes as new commits and don't rewrite its history.
- When I ask you to merge, land only clean commits on the target branch.
  Squash the branch, or fold fixes into the commits they fix, then rebase and fast-forward.
  Use a merge commit only between long-lived branches, such as `release/` into `main`.

## These instructions

This file is a symlink into a git repo; resolve it to find the checkout.
Skills that are symlinks into the same checkout come from it too.
Change them there, not through the link, and read the checkout's `AGENTS.md` first.
Run `install.sh --update` in the checkout to pick up the latest version.
