# Personal agent instructions

## Domain docs

My domain notes live under `agent-ws/docs/` in each repo, never at the repo root:

- `agent-ws/docs/CONTEXT.md` — the domain glossary
- `agent-ws/docs/adr/` — architecture decision records

`agent-ws/` is gitignored everywhere, so it is mine: local working notes, never committed, never reviewed,
not seen by teammates. Read the ADRs that touch the area you are working in, and use the glossary's terms
rather than drifting to synonyms.

A repo's own `AGENTS.md` is shared with the team. Don't put my personal working preferences there — they
belong here, in `agent-ws/`, or in the skill that uses them.

## Specs and features

Specs live at `agent-ws/features/<feature-slug>/spec.md`. One spec per feature; edit in place rather than
creating a second slug for the same thing.
