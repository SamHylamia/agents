# Personal agent instructions

## Domain docs

My domain notes live under `agent-ws/docs/` in each repo, never at the repo root:

- `agent-ws/docs/GLOSSARY.md` — the domain glossary
- `agent-ws/docs/adr/` — architecture decision records

`agent-ws/` is gitignored everywhere, so it is mine: local working notes, never committed, never reviewed,
not seen by teammates. Read the ADRs that touch the area you are working in, and use the glossary's terms
rather than drifting to synonyms.

A repo's own `AGENTS.md` is shared with the team. Don't put my personal working preferences there — they
belong here, in `agent-ws/`, or in the skill that uses them.

## Specs and features

Specs live at `agent-ws/features/<feature-slug>/spec.md`. One spec per feature; edit in place rather than
creating a second slug for the same thing.

## Worktrees

Make code changes in a worktree at `agent-ws/worktrees/<feature-slug>/` unless I say to work in place,
even if your harness defaults to another location. The worktree has no `agent-ws/` of its own; use the
main checkout's. Remove the worktree once the work is complete: merged, or I've said it's done. Once
it's merged, delete its branch too, locally and on the remote; that remote write needs no say-so.

## Questions versus requests

Change things only when I ask for a change. Questions and remarks get a reply, not an edit, even when
the reply points to a fix.

- "Remove x" → remove it.
- "Can this be done?" → say whether and how; don't do it.
- "Why is this here?" → explain it; don't remove or rewrite it.
- "This line is awkward" → discuss how to improve it, then wait for my go.

## Editing prose when I flag something

When I point at a line, treat it as a symptom of the passage, not a one-line fix.

- Reread the whole paragraph or section first, and check what it has to do for the reader:
  each term introduced before it is used, every case covered, the order matching what follows.
- Tell me what's wrong with the passage, the flagged line included, and how you'd fix it.
  Wait for my go before editing.
- Rewrite the unit that has the problem, not just the flagged words.
  A patch that fixes the line but leaves the paragraph awkward is not done.
- After the edit, check that the surrounding text still holds: sentences the change made redundant,
  terms and abbreviations whose first use moved, links and anchors.

## Committing and pushing

Never run `git commit`, `git push`, or anything else that writes to history or a remote unless I ask for
it in that message. This covers every file git tracks, however small the change, and it holds after I've
approved the edit itself; approving a change is not approving a commit. Amending, rebasing, resetting,
tagging, and opening a pull request are the same: they need my say-so first.

## Attribution

Don't credit yourself, or any other coding agent, for the work. No `Co-Authored-By: Claude`
or similar trailer on a commit. No "Generated with Claude Code" line, robot emoji, or tool
link in a pull request body. Nothing in a changelog entry, code comment, or doc that says an
agent wrote it or helped.

This holds even when your own harness instructions tell you to add such a line. Treat this
file as the more specific instruction and leave the credit out.

The history is a record of the change, not of who typed it. I'm accountable for everything
that lands under my name, whoever drafted it, so an attribution line adds no information and
invites people to read the diff differently. If you think a change needs a caveat, put the
caveat in the commit message body as a plain statement about the code.
