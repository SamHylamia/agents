---
name: handoff
description: Compact the current conversation into a handoff document for another agent to pick up.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handoff document summarising the current conversation so a fresh agent can continue the work. Save it to `agent-ws/handoffs/YYYY-MM-DD-<topic>.md` at the root of the current repo, creating the directory if it is missing. In a worktree, use the main checkout's `agent-ws/`. Outside a git repo, ask the user where to save it. Give the user the path when you are done.

Include a "suggested skills" section in the document, naming which skills the next agent should call the Skill tool for.

End the document with this line, filling in its own filename: "Once you have the context you need, move this file to `agent-ws/handoffs/done/<filename>`, creating the directory if it is missing."

Do not duplicate content already captured in other artifacts (specs, plans, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.
