# agents

My coding-agent configuration in one place, readable by Claude Code and GitHub Copilot
(CLI and VS Code). Two things live here:

- `instructions.md`, the personal instruction file every agent gets.
- `skills/`, one directory per skill, each holding a `SKILL.md`.

```
AGENTS.md          guide for agents working on this repo
instructions.md
skills/
  unslop/
    SKILL.md
```

## Install

This repo is private, so clone it over SSH and run the installer. Keep the clone: what
gets installed is symlinks pointing back into it.

```sh
git clone git@github.com:SamHylamia/agents.git ~/.local/share/agents
~/.local/share/agents/install.sh
```

To pull new work later, `--update` fast-forwards the checkout first:

```sh
~/.local/share/agents/install.sh --update
```

That refuses to touch a checkout with uncommitted changes or a detached HEAD, and installs
what is on disk when origin is unreachable. Since this is also where you write skills, it
will never discard your edits to pick up someone else's.

## Usage

```sh
./install.sh                       # instructions.md and every skill, for your user
./install.sh unslop                # one skill, instructions.md untouched
./install.sh --instructions-only   # instructions.md alone
./install.sh --skills-only         # skills alone
./install.sh --project ~/work/api  # vendor skills into a project repo
./install.sh --dry-run             # print the plan, change nothing
./install.sh --uninstall           # undo
```

Naming skills on the command line means you want those skills, so instructions.md is left
alone in that case.

The installer replaces a symlink only when it already points into this checkout or when it
dangles, which is what a renamed or moved clone leaves behind. A live link to somewhere
else, or a real file, gets a warning and stays put.

A global install, or uninstall, that touches skills also prunes links left by skills this
checkout has dropped: any dangling link in the skills directories that points under `skills/`
here. Dangling links to anywhere else are left alone.

## instructions.md

Claude Code and Copilot read personal instructions from different filenames.
The installer links the same file under both:

| Target                               | Read by     |
| ------------------------------------ | ----------- |
| `~/.claude/CLAUDE.md`                | Claude Code |
| `~/.copilot/copilot-instructions.md` | Copilot     |

`instructions.md` keeps personal notes in an `agent-ws/` directory at each repo's root, so the
same install adds `/agent-ws/` to git's global excludes file. That is the file `core.excludesFile`
names, or `~/.config/git/ignore` when it is unset. The leading slash matches the directory at a
repo's root only. `--uninstall` takes the line out again.

`--project` never writes `instructions.md`.
A project's `AGENTS.md` belongs to its team, and these instructions are personal.

## Skill install targets

Global installs symlink each skill directory into one location per agent, each agent's own:

| Target               | Read by              |
| -------------------- | -------------------- |
| `~/.claude/skills/`  | Claude Code          |
| `~/.copilot/skills/` | Copilot CLI, VS Code |

Both agents can move their config root, and `install.sh` follows them. Claude Code's is
`CLAUDE_CONFIG_DIR`, which replaces `~/.claude` in both tables. Copilot CLI's is
`COPILOT_HOME`, then `XDG_CONFIG_HOME/copilot`, then `~/.copilot`.

Symlinks mean one edit in this repo reaches every agent. Claude Code documents support for
symlinked skill directories and reloads them without a restart. Copilot CLI loads skills at
startup, so restart it.

## Project installs

`--project` puts skills inside a repo so teammates get them from a checkout:

```
<proj>/.github/skills/<name>/   real files
<proj>/.claude/skills/<name>    relative symlink to the above
```

`.claude/skills` alone would be enough for both agents, but Copilot's other surfaces
(code review, cloud agent) look at `.github/skills` first, so both exist. The relative symlink
keeps a single copy of the content under version control. Pass `--duplicate` to write two real
copies instead, which is the safer choice for teams on Windows without `core.symlinks`.

## Where things live, per agent

Project level:

| Directory         | Claude Code | Copilot |
| ----------------- | ----------- | ------- |
| `.claude/skills/` | yes         | yes     |
| `.github/skills/` | no          | yes     |
| `.agents/skills/` | no          | yes     |
| `AGENTS.md`       | yes         | yes     |

Personal level:

| Directory                            | Claude Code | Copilot |
| ------------------------------------ | ----------- | ------- |
| `~/.claude/skills/`                  | yes         | no      |
| `~/.copilot/skills/`                 | no          | yes     |
| `~/.agents/skills/`                  | no          | yes     |
| `~/.claude/CLAUDE.md`                | yes         | no      |
| `~/.copilot/copilot-instructions.md` | no          | yes     |

No single personal directory covers both, which is why the installer writes two links per
thing.

## Frontmatter

Stick to `name` and `description`. Every agent reads both, and `description` is what each one
matches against to decide when a skill applies. Anything else is agent-specific: Claude Code
adds `disable-model-invocation`, `argument-hint`, `allowed-tools`, `when_to_use`, and `context`.
Unknown keys are preserved rather than
rejected, so an agent-specific field is safe to add, it just does nothing elsewhere.

The directory name is what you type to invoke a skill. Keep it lowercase with dashes, and keep
it identical to the frontmatter `name`, which Copilot requires.

## Updating from upstream

`sources.toml` records where each skill came from.

```sh
./update.sh            # check everything, prompt per change
./update.sh unslop     # one skill
./update.sh --check    # diffs only, never writes
./update.sh --yes      # accept everything, for CI
```

`update.sh` downloads the recorded ref, diffs it against the local copy, and asks before
overwriting. Local edits survive unless you accept the upstream version, so read the diff.

A skill written here rather than collected has no entry at all, so `update.sh` counts it as
skipped every run. That is the expected output, not a missing source.

A skill you have edited on purpose gets `fork = "yes"` in its `sources.toml` entry. `update.sh`
still prints its diff every run, so upstream changes stay visible, but it will not overwrite
that skill, `--yes` included. Merge what you want from the diff by hand.

Some publishers ship per-vendor sidecars next to `SKILL.md`, an `agents/openai.yaml` and the
like, that only their own tooling reads. `IGNORE_NAMES` in `lib/common.sh` lists what to drop:
`update.sh` strips those paths from what it downloads and excludes them from its diffs, so a
skill without them still reads as up to date and accepting an upstream version never puts them
back.

Public sources need no auth. To pull a skill out of a private repo, set `GITHUB_TOKEN` or
`GH_TOKEN` and `update.sh` fetches through the authenticated API instead.

## Working in this repo

`AGENTS.md` at the root is this repo's own guide for agents.
It holds only what an agent could not work out from the files themselves.

There is no `.claude/skills/` here. A global install already puts every skill in this repo on
your path, so a second set of links inside the repo bought nothing and listed each skill twice.

## Skills

| Skill             | What it does                                       | From     | License |
| ----------------- | -------------------------------------------------- | -------- | ------- |
| `unslop`          | Cuts AI tells, adds voice back                     | [pstack] | MIT     |
| `grilling`        | Interviews you in rounds to stress-test a plan     | [pocock] | MIT     |
| `handoff`         | Compacts the session into a doc for the next agent | [pocock] | MIT     |

[pstack]: https://github.com/cursor/plugins/tree/main/pstack/skills/unslop
[pocock]: https://github.com/mattpocock/skills/tree/main/skills

`handoff` carries `disable-model-invocation: true`, so it runs only when you ask for it by name.
`unslop` and `grilling` can fire on their own.

`unslop` is forked from upstream, which disables model invocation.
Here agents may invoke it.
`instructions.md` tells them to run it on any prose they save or publish.

`handoff` is forked from upstream, which saves the document to the OS temp directory. Here it
goes to `agent-ws/handoffs/` in the repo, so it survives a reboot and sits next to the plans and
specs it points to. Each handoff ends by telling its reader to move it to `agent-ws/handoffs/done/`
once read, so the folder holds only handoffs nobody has picked up. The fork also drops ADRs from
the artifacts it references instead of copying. Reach for it only when the work has to travel,
to another harness, another directory, or a side task you fork off while staying in your own
session. Everything else at a phase boundary is `/compact`.
