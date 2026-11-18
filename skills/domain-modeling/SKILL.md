---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the _active_ discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. (Merely _reading_ `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## File structure

Domain docs live under `agent-ws/docs/`, **not** at the repo root. `agent-ws/` is gitignored, so these are
local working notes: never committed, never reviewed, not seen by teammates. Most repos have a single
context:

```text
/
├── agent-ws/docs/
│   ├── GLOSSARY.md
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

If `agent-ws/docs/GLOSSARY-MAP.md` exists, the repo has multiple contexts. The map lists them and points to
where each one's `GLOSSARY.md` lives; system-wide ADRs stay in `agent-ws/docs/adr/`.

Create files lazily: only when you have something to write. If no `GLOSSARY.md` exists, create one when the
first term is resolved. If no `agent-ws/docs/adr/` exists, create it when the first ADR is needed.

When a decision belongs in the committed record rather than in local notes, the repo's own documentation
tree is its home — check the repo's `AGENTS.md` for where that is.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update `GLOSSARY.md` right there. Don't batch these up: capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

`GLOSSARY.md` should be totally devoid of implementation details. Do not treat `GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Let the repo's own vocabulary win

Many repos already have a controlled vocabulary that predates `GLOSSARY.md`, such as an abbreviations table, unit
naming rules, a coding standard. It wins. Check it before naming anything, and never introduce a new
abbreviation without adding it there.
`GLOSSARY.md` records domain concepts; it does not override the repo's identifier conventions.

When your output names a domain concept, use the term as the repo defines it, then as `GLOSSARY.md` defines it.
Don't drift to synonyms. If the concept is in neither, that's a signal:
Either you're inventing language the project doesn't use, or there's a real gap worth recording.

### Flag conflicts, never override them silently

If your work contradicts an existing ADR, surface it explicitly rather than quietly doing the other thing:

> _Contradicts ADR-0002 (violations never clear in monitoring) — but worth reopening because…_

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Use the format in [ADR-FORMAT.md](./ADR-FORMAT.md).
