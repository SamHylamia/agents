# agents

My coding-agent configuration in one place, readable by Claude Code and GitHub Copilot
(CLI and VS Code). Two things live here:

- `AGENTS.md`, the personal instruction file every agent gets.
- `skills/`, one directory per skill, each holding a `SKILL.md`.

```
AGENTS.md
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
./install.sh                       # AGENTS.md and every skill, for your user
./install.sh unslop                # one skill, AGENTS.md untouched
./install.sh --agents-only         # AGENTS.md alone
./install.sh --skills-only         # skills alone
./install.sh --project ~/work/api  # vendor skills into a project repo
./install.sh --dry-run             # print the plan, change nothing
./install.sh --uninstall           # undo
```

Naming skills on the command line means you want those skills, so AGENTS.md is left alone
in that case.

The installer replaces a symlink only when it already points into this checkout or when it
dangles, which is what a renamed or moved clone leaves behind. A live link to somewhere
else, or a real file, gets a warning and stays put.

## AGENTS.md

No agent reads a file called `AGENTS.md` from your home directory, and the two of them
disagree on the name, so the installer links the same file under two names:

| Target                               | Read by     |
| ------------------------------------ | ----------- |
| `~/.claude/CLAUDE.md`                | Claude Code |
| `~/.copilot/copilot-instructions.md` | Copilot     |

`--project` never writes AGENTS.md. A project's `AGENTS.md` belongs to that project and its
team, and these are my personal instructions, so mixing the two would be wrong.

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

`AGENTS.md` at the root is picked up as project context, which is a useful side effect: you see
what you are about to install.

There is no `.claude/skills/` here. A global install already puts every skill in this repo on
your path, so a second set of links inside the repo bought nothing and listed each skill twice.

## Skills

| Skill             | What it does                                       | From     | License |
| ----------------- | -------------------------------------------------- | -------- | ------- |
| `unslop`          | Cuts AI tells, adds voice back                     | [pstack] | MIT     |
| `grilling`        | Interviews you in rounds to stress-test a plan     | [pocock] | MIT     |
| `domain-modeling` | Sharpens terminology, writes GLOSSARY.md and ADRs   | [pocock] | MIT     |
| `grill-with-docs` | Runs the two above together                        | [pocock] | MIT     |
| `to-spec`         | Writes the conversation up as a spec, no interview | [pocock] | MIT     |
| `to-qa`           | Writes the grilling session up as a Q&A record     | local    | n/a     |
| `handoff`         | Compacts the session into a doc for the next agent | [pocock] | MIT     |

[pstack]: https://github.com/cursor/plugins/tree/main/pstack/skills/unslop
[pocock]: https://github.com/mattpocock/skills/tree/main/skills

`grill-with-docs` is a two-line skill whose whole body is "invoke `grilling` and
`domain-modeling`", so both have to be installed for it to do anything. It, `to-spec`, `to-qa`,
and `handoff` carry `disable-model-invocation: true`, meaning you ask for those four by name;
`grilling` and `domain-modeling` can fire on their own.

`to-spec` is deliberately forked from upstream. There it files the spec in an issue tracker,
which takes a `setup-matt-pocock-skills` skill this repo does not collect; here it writes
`agent-ws/features/<feature>/spec.md` in the target repo and files nothing. It is marked
`fork = "yes"`, so `update.sh` shows its diff without ever reverting the fork.

`to-qa` is written here rather than collected. Nothing upstream records a grilling session, and
the two skills that come closest point the wrong way. Matt's `to-questionnaire` sends questions
out to someone who knows more than you do, and swe-workflow's `log-decisions` keeps a journal as
you work instead of reading one back off a finished session. `to-qa` is the other half of
`to-spec`. Run after the same grilling, it writes `agent-ws/features/<feature>/qa.md` beside the
spec, one entry per question with the options offered, what was recommended, and what you took.
The spec says what is being built. The Q&A record says what else was on the table. Re-grill the
same feature later and it appends a session rather than rewriting the old one.

`handoff` is upstream's, unforked, and it is the one skill here that writes outside the repo. The
document lands in the OS temp directory, which is deliberate, since a handoff is transit and not
something you maintain. Ask for the path and copy it somewhere durable if the next session is not
starting soon, because some environments clear temp between runs. Reach for it only when the work
has to travel, to another harness, another directory, a colleague, or a side task you fork off
while staying in your own session. Everything else at a phase boundary is `/compact`.
