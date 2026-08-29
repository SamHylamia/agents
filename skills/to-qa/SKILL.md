---
name: to-qa
description: "Record a grilling session as a Q&A file: every question, the options offered, and the answer taken."
disable-model-invocation: true
---

Turn the grilling session already in the conversation into a **Q&A record**. Do NOT interview the user; write up what has already been said.

The record is the interview, not the design. A spec says what is being built. The record says what else was on the table and why it was closed, so a question settled in August is not argued from scratch again in November.

## Process

### 1. Walk the rounds

Go through the session in order, round by round, and give every question put to the user an entry. That includes the ones that do not look like wins:

- answers the user gave that were not among the options offered
- questions a later answer closed before the user ever answered them, named with the answer that closed them
- questions still open when the session ended

Distil each question down to the decision it put to the user. Complete beats verbatim, so no question goes missing and none is pasted at full length.

Never invent an answer. Where the transcript does not settle a question, the answer is `Open`, whatever you recommended at the time.

Two entries earn extra care:

- **An answer that overrode the recommendation.** Record the user's reason in their own words. That is the line you will come back for.
- **A deviation from a requirement**, in a regulated or safety-critical repo. Name the requirement and the change request it needs upstream. The record is the recorded decision that a deviation requires.

### 2. Write the file

Write to `agent-ws/features/<feature-slug>/qa.md`, relative to the repo root, using the same slug `to-spec` uses so the record and the spec sit in one directory. Reuse the slug of an existing spec rather than coining a second one for the same work. Create the directories if they are missing.

Where the file already exists, append this session and leave the earlier ones alone. They record what was believed at the time. Where this session reverses an earlier answer, mark the old entry superseded by the new one.

Number questions continuously through a session, so `Q7` names one question. Grilling restarts its numbering every round; the record does not.

Tell the user the path you wrote, and stop there.

## What the record leaves out

- Reasoning that already has an ADR. Link the ADR and move on.
- The design itself. Options and reasons live here, the shape of the thing lives in the spec.
- Facts nothing hung on. A fact a sub-agent found earns a line only where a decision rested on it.

<qa-template>

# Q&A: <topic>

## Session <n>, <YYYY-MM-DD>

**Spec:** path to the spec, or "none yet".
**Open:** the numbers of the questions this session left unanswered. Omit the line where there are none.

### Round <n>

#### Q<n> <short question title>

**Asked:** the decision this put to the user, in a sentence or two.
**Options:** the choices offered, slash separated. "None offered" where the question was open ended.
**Recommended:** the answer you recommended.
**Answer:** what the user accepted. "As recommended" where they took the recommendation, `Open` where the session ended without one, `Closed by Q<n>` where a later answer removed the question.
**Because:** the user's reason, in their own words where they gave one. Required where the answer differs from the recommendation, omitted where the user simply agreed.
**Rests on:** a fact from the codebase or a sub-agent, with its source. Omit where the decision rested on nothing outside the conversation.
**Deviation:** the requirement this departs from, and the change request it needs upstream. Omit where there is none.
**Superseded by:** the later question that reversed this answer. Added to the old entry when a later session revisits it.

</qa-template>
