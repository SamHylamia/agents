# agents

My coding-agent configuration in one place, readable by Claude Code, GitHub Copilot
(CLI and VS Code), and oh-my-pi. Two things live here:

- `AGENTS.md`, the personal instruction file every agent gets.
- `skills/`, one directory per skill, each holding a `SKILL.md`.

The flat skills layout is not a preference. oh-my-pi's skill discovery is non-recursive, one
skill per directory directly under a `skills/` root, so no category folders.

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

No agent reads a file called `AGENTS.md` from your home directory, and the three of them
disagree on the name, so the installer links the same file under three names:

| Target                               | Read by     |
| ------------------------------------ | ----------- |
| `~/.claude/CLAUDE.md`                | Claude Code |
| `~/.copilot/copilot-instructions.md` | Copilot     |
| `~/.omp/agent/AGENTS.md`             | oh-my-pi    |

oh-my-pi's global path has to be exactly that one. It keeps a single user-level context file
and lets the highest-priority discovery provider win, and its own `~/.omp/agent/AGENTS.md`
outranks the other agents' files it also reads. Anywhere else gets shadowed. `~/.agent[s]/AGENTS.md`
is read too, but at a lower priority than `~/.claude/CLAUDE.md`, so a link there would never
be the file that loads. See [context files](https://omp.sh/docs/context-files).

`install.sh` asks `omp config path` for that directory when omp is installed, since profiles,
XDG relocation, and `PI_CODING_AGENT_DIR` all move it. Without omp on `PATH` it falls back to
`~/.omp/agent`.

oh-my-pi splits what the other two put in one file. `AGENTS.md` is injected at session start,
`RULES.md` rides along on every request, and `SYSTEM.md` and `APPEND_SYSTEM.md` change the
system prompt. If an instruction has to stay enforced deep into a long session, it belongs in
`~/.omp/agent/RULES.md`, which this installer deliberately leaves alone.

`--project` never writes AGENTS.md. A project's `AGENTS.md` belongs to that project and its
team, and these are my personal instructions, so mixing the two would be wrong.

## Skill install targets

Global installs symlink each skill directory into the three locations that between them
cover all three agents:

| Target               | Read by               |
| -------------------- | --------------------- |
| `~/.claude/skills/`  | Claude Code, oh-my-pi |
| `~/.copilot/skills/` | Copilot CLI, VS Code  |
| `~/.agents/skills/`  | Copilot, oh-my-pi     |

oh-my-pi's own global skills directory is `~/.omp/agent/skills/`, but it
[also discovers](https://omp.sh/docs/skills) `~/.claude/skills/`, so it picks these up from
the Claude Code link and needs no fourth one.

Copilot CLI relocates its config root with `COPILOT_HOME`, so `install.sh` honours that
first, then `XDG_CONFIG_HOME/copilot`, then `~/.copilot`.

Symlinks mean one edit in this repo reaches every agent. Claude Code documents support for
symlinked skill directories and reloads them without a restart. Copilot CLI and oh-my-pi
load skills at startup, so restart those.

## Project installs

`--project` puts skills inside a repo so teammates get them from a checkout:

```
<proj>/.github/skills/<name>/   real files
<proj>/.claude/skills/<name>    relative symlink to the above
```

`.claude/skills` alone would be enough for all three agents, but Copilot's other surfaces
(code review, cloud agent) look at `.github/skills` first, so both exist. The relative symlink
keeps a single copy of the content under version control. Pass `--duplicate` to write two real
copies instead, which is the safer choice for teams on Windows without `core.symlinks`.

## Where things live, per agent

Project level:

| Directory         | Claude Code | Copilot | oh-my-pi    |
| ----------------- | ----------- | ------- | ----------- |
| `.claude/skills/` | yes         | yes     | yes         |
| `.github/skills/` | no          | yes     | yes         |
| `.agents/skills/` | no          | yes     | yes         |
| `.omp/skills/`    | no          | no      | yes, native |
| `AGENTS.md`       | yes         | yes     | yes         |

Personal level:

| Directory                            | Claude Code | Copilot | oh-my-pi    |
| ------------------------------------ | ----------- | ------- | ----------- |
| `~/.claude/skills/`                  | yes         | no      | yes         |
| `~/.copilot/skills/`                 | no          | yes     | no          |
| `~/.agents/skills/`                  | no          | yes     | yes         |
| `~/.omp/agent/skills/`               | no          | no      | yes, native |
| `~/.claude/CLAUDE.md`                | yes         | no      | yes         |
| `~/.copilot/copilot-instructions.md` | no          | yes     | yes         |
| `~/.agents/AGENTS.md`                | no          | no      | yes         |
| `~/.omp/agent/AGENTS.md`             | no          | no      | yes, native |

No single personal directory covers all three, which is why the installer writes three links
per thing. oh-my-pi is the generous one: it reads every other agent's config as well as its
own. For context files that generosity has a catch. Only one user-level file survives, chosen
by provider priority, and the order is `~/.omp/agent` (100), `~/.claude` (80), `~/.agent[s]`
(70), `~/.copilot` (30). Write oh-my-pi's own path or expect to be shadowed.

## Frontmatter

Stick to `name` and `description`. Every agent reads both, and `description` is what each one
matches against to decide when a skill applies. Anything else is agent-specific: Claude Code
adds `disable-model-invocation`, `allowed-tools`, `when_to_use`, and `context`; oh-my-pi adds
`globs`, `alwaysApply`, and `hide`. Unknown keys are preserved rather than rejected, so an
agent-specific field is safe to add, it just does nothing elsewhere.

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
| `domain-modeling` | Sharpens terminology, writes CONTEXT.md and ADRs   | [pocock] | MIT     |
| `grill-with-docs` | Runs the two above together                        | [pocock] | MIT     |
| `to-spec`         | Writes the conversation up as a spec, no interview | [pocock] | MIT     |

[pstack]: https://github.com/cursor/plugins/tree/main/pstack/skills/unslop
[pocock]: https://github.com/mattpocock/skills/tree/main/skills

`grill-with-docs` is a two-line skill whose whole body is "invoke `grilling` and
`domain-modeling`", so both have to be installed for it to do anything. It and `to-spec` carry
`disable-model-invocation: true`, meaning you ask for those two by name; `grilling` and
`domain-modeling` can fire on their own.

`to-spec` is deliberately forked from upstream. There it files the spec in an issue tracker,
which takes a `setup-matt-pocock-skills` skill this repo does not collect; here it writes
`agent-ws/features/<feature>/spec.md` in the target repo and files nothing. It is marked
`fork = "yes"`, so `update.sh` shows its diff without ever reverting the fork.
