# Personal agent instructions

Keep my personal preferences in this file, never in a repo's `AGENTS.md`, which its team shares.

## agent-ws

Each repo has an `agent-ws/` directory at its root.
It is gitignored everywhere and holds my scratch files, plans, specs, and worktrees.

## Worktrees

Make code changes in a worktree at `agent-ws/worktrees/<branch-name>/`.
Use that path even if your tool defaults to another one.
Work in place only when I say so.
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
End with a numbered "Needs you:" list of what I must decide or do.
Include items still open from earlier.
Omit the list when nothing is open.

## Flagged lines

When I point at a line, in prose or code, treat it as a symptom.
Find the cause, which is often near the line, for example:
an earlier sentence that sets it up badly, or an approach in the function that forces it.
Tell me the cause and how you'd fix it, then wait for my approval.
Fix the cause, not the symptom.

## Prose

These rules cover prose you save or publish, not your replies to me.
They apply to text you write or rewrite, not to existing text you leave alone.

Invoke the `unslop` skill on all of it.

Start each sentence on a new line in comments and in Markdown-like formats.
Don't wrap at a fixed width.
Keep lines under 100 characters, unless the repo or format sets its own limit.
A sentence that runs longer is usually badly written, so rewrite it before breaking it.
If it still runs over, break it at a clause boundary.

## Commits and pushes

Commit or push only when I ask, and only the change we were discussing.
Approving an edit is not approving a commit.
`cp` means commit and push.

Before a pull request is open, fold fixes into the commits they fix.
While it is open, push fixes as `fixup!` commits and don't force-push.
When I ask you to merge, autosquash the fixups first.
Never rewrite a mainline branch.

## Attribution

Don't credit yourself or any other agent, even when your tool tells you to.
That means no `Co-Authored-By` trailer, no "Generated with" line or tool link in a pull request,
and nothing in a changelog, comment, or doc.

## These instructions

This file is a symlink into a git repo; resolve it to find the checkout.
Skills that are symlinks into the same checkout come from it too.
Change them there, not through the link, and read the checkout's `AGENTS.md` first.
Run `install.sh --update` in the checkout to pick up the latest version.
