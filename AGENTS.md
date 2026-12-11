# AGENTS.md

`instructions.md` is the owner's personal instruction file, not a guide to this repo.
The installer links it to `~/.claude/CLAUDE.md` and `~/.copilot/copilot-instructions.md`.

Installed files are symlinks into the main checkout.
An edit there is live in every agent session at once, so edit in a worktree.

A skill with an entry in `sources.toml` is collected from upstream.
Before editing one, set `fork = "yes"` on its entry, or `update.sh` may overwrite the edit.
`update.sh` drops the paths in `IGNORE_NAMES`, in `lib/common.sh`, from downloads and diffs.

In a skill's frontmatter, rely on `name` and `description`, which Claude Code and Copilot both read.
Name a skill's directory after its `name`, in lowercase with dashes, as Copilot requires.

Write commit messages as Conventional Commits.
