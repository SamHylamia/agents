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

## Line breaks in prose

In Markdown and code comments, start each sentence on a new line.
Don't wrap at a fixed width.
Keep lines under 100 characters, or under the line length the repo sets.
A sentence that runs longer is usually badly written, so rewrite it before breaking it.
If it still runs over, break it at a clause boundary.
Apply this to text you write or rewrite, and leave the rest as it is.

## Commits and pushes

Never commit, push, amend, rebase, reset, tag, or open a pull request unless I ask for it.
An ask covers the change it names, including fixes I approve along the way.
It ends once that change is committed or pushed.
It doesn't cover unrelated changes made in the meantime.
Approving an edit is not approving a commit.

Fold a fix into the commit it fixes when that commit hasn't been pushed to `main`:
amend it if it is the last commit, otherwise commit with `--fixup` and autosquash.
Before a branch merges into `main`, rebase it so each commit is one complete change.
Leave no fix-up commits.

## Attribution

Don't credit yourself or any other agent, even when your tool tells you to.
That means no `Co-Authored-By` trailer, no "Generated with" line or tool link in a pull request,
and nothing in a changelog, comment, or doc.
