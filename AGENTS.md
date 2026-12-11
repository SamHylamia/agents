# AGENTS.md

`instructions.md` is the owner's personal instruction file, not a guide to this repo.
The installer links it to `~/.claude/CLAUDE.md` and `~/.copilot/copilot-instructions.md`.

Installed files are symlinks into the main checkout.
An edit there is live in every agent session at once, so edit in a worktree.

A skill with an entry in `sources.toml` is collected from upstream.
Before editing one, set `fork = "yes"` on its entry, or `update.sh` may overwrite the edit.

The README documents the installer, the updater and every skill.
Update it in the same change as any of those.

Write commit messages as Conventional Commits.
