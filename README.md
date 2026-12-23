# agents

My coding-agent configuration, readable by Claude Code and GitHub Copilot, CLI and VS Code.

```
AGENTS.md          guide for agents working on this repo
instructions.md    personal instructions every agent gets
skills/<name>/     one directory per skill, each with a SKILL.md
sources.toml       upstream origin of each collected skill
install.sh         links instructions.md and skills into each agent's config
update.sh          pulls upstream changes into collected skills
lib/common.sh      helpers both scripts share
```

## Install

Clone the repo and run the installer.
The installer creates symlinks into the clone, so keep the clone.

```sh
git clone git@github.com:SamHylamia/agents.git ~/.local/share/agents
~/.local/share/agents/install.sh
```

To pick up new work later, run the installer with `--update`.
It fast-forwards the checkout from origin first.

```sh
~/.local/share/agents/install.sh --update
```

`--update` refuses a checkout with uncommitted changes or a detached HEAD.
When origin is unreachable, it installs what is on disk.
It never discards your edits to pick up someone else's.

## Usage

```sh
./install.sh                       # instructions.md and every skill, for your user
./install.sh unslop                # one skill, instructions.md untouched
./install.sh --instructions-only   # instructions.md alone
./install.sh --skills-only         # skills alone
./install.sh --project ~/work/api  # copy skills into a project repo
./install.sh --dry-run             # print the plan, change nothing
./install.sh --uninstall           # undo
./install.sh --list                # list the skills
```

The installer only replaces or removes links that point into this checkout or dangle.
It warns about any other link or real file and leaves it in place.

## instructions.md

Claude Code and Copilot read personal instructions from different files.
The installer links `instructions.md` to both:

| Target                               | Read by     |
| ------------------------------------ | ----------- |
| `~/.claude/CLAUDE.md`                | Claude Code |
| `~/.copilot/copilot-instructions.md` | Copilot     |

`instructions.md` keeps personal files in an `agent-ws/` directory at each repo's root.
The installer adds `/agent-ws/` to git's global excludes file, so no repo has to ignore it.
That file is the one `core.excludesFile` names, or `~/.config/git/ignore` when it is unset.
The leading slash matches the directory at a repo's root only.
`--uninstall` removes the line.

`--project` never writes `instructions.md`.
A project's `AGENTS.md` belongs to its team, and these instructions are personal.

## Skill install targets

A global install links each skill directory into each agent's skills directory:

| Target               | Read by              |
| -------------------- | -------------------- |
| `~/.claude/skills/`  | Claude Code          |
| `~/.copilot/skills/` | Copilot CLI, VS Code |

The installer follows each agent's config root.
For Claude Code, `CLAUDE_CONFIG_DIR` replaces `~/.claude` in both tables.
For Copilot CLI, the root is `COPILOT_HOME`, then `XDG_CONFIG_HOME/copilot`, then `~/.copilot`.

Copilot also reads `.agents/skills/` and `~/.agents/skills/`, which the installer leaves alone.

Claude Code reloads symlinked skills without a restart.
Copilot CLI loads skills at startup, so restart it after an edit.

## Project installs

`--project` puts skills inside a repo, so teammates get them from a checkout:

```
<proj>/.github/skills/<name>/   real files
<proj>/.claude/skills/<name>    relative symlink to the above
```

Both agents read `.claude/skills`.
Copilot's code review and cloud agent look in `.github/skills` first, so the installer writes both.
The symlink keeps one copy of each skill under version control.
`--duplicate` writes two real copies instead.
Use it for teams on Windows without `core.symlinks`.

## Updating from upstream

`sources.toml` records where each collected skill came from.

```sh
./update.sh            # check every skill, ask per change
./update.sh unslop     # one skill
./update.sh --check    # diffs only, never writes
./update.sh --yes      # accept every change, for CI
```

`update.sh` downloads the recorded ref and diffs it against the local copy.
It asks before it overwrites anything.
Your edits survive unless you accept the upstream version, so read the diff.

A skill written here has no entry in `sources.toml`, so `update.sh` reports it as skipped.

Public sources need no auth.
For a skill in a private repo, set `GITHUB_TOKEN` or `GH_TOKEN`.
`update.sh` then fetches through the authenticated API.

## Skills

| Skill             | What it does                                         | From     | License |
| ----------------- | ---------------------------------------------------- | -------- | ------- |
| `unslop`          | Cuts AI tells from writing                           | [pstack] | MIT     |
| `grilling`        | Interviews you in rounds to stress-test a plan       | [pocock] | MIT     |
| `handoff`         | Compacts the session into a document for a new agent | [pocock] | MIT     |
| `review-response` | Works through pull request review comments with you  | here     |         |

[pstack]: https://github.com/cursor/plugins/tree/main/pstack/skills/unslop
[pocock]: https://github.com/mattpocock/skills/tree/main/skills

`handoff` runs only when you invoke it by name.
Agents can invoke the other skills on their own.

`unslop`, `grilling` and `handoff` are forks:

- `unslop`: upstream disables model invocation, and this fork allows it.
  `instructions.md` tells agents to run it on docs, pull request descriptions and long passages.
- `grilling`: this fork adds a rule for regulated codebases.
  A conflict with a requirement goes to you as a question, never into the code.
  It also looks up simple facts directly, and uses a sub-agent only for a broad search.
- `handoff`: this fork saves to `agent-ws/handoffs/` in the repo, not the OS temp directory.
  Each handoff tells its reader to move it to `agent-ws/handoffs/done/` once read.
  The fork also drops ADRs from the artifacts a handoff points to.

Use `handoff` when work has to move to another harness or directory, or to a side task.
Within one session, `/compact` does the job.
