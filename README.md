# agent-skills

Skills I collect for my workflow, in one place, readable by Claude Code, GitHub Copilot
(CLI and VS Code), and oh-my-pi.

Each skill is a directory under `skills/` holding a `SKILL.md`. That layout is not a
preference. oh-my-pi discovers skills exactly one level under a `skills/` root and ignores
anything nested deeper, so skills stay flat here with no category folders.

```
skills/
  unslop/
    SKILL.md
```

## Install

This repo is private, so clone it over SSH and run the installer. Keep the clone: the
installed skills are symlinks pointing back into it.

```sh
git clone git@github.com:SamHylamia/agent-skills.git ~/.local/share/agent-skills
~/.local/share/agent-skills/install.sh
```

To pull new skills later, `--update` fast-forwards the checkout first:

```sh
~/.local/share/agent-skills/install.sh --update
```

That refuses to touch a checkout with uncommitted changes or a detached HEAD, and installs
what is on disk when origin is unreachable. Since this is also where you author skills,
it will never discard your edits to pick up someone else's.

## Usage

```sh
./install.sh                       # every skill, for your user
./install.sh unslop                # one skill
./install.sh --project ~/work/api  # vendor into a project repo
./install.sh --dry-run             # print the plan, change nothing
./install.sh --uninstall           # undo
```

Global installs symlink each skill directory into the three locations that between them
cover all three agents:

| Target               | Read by                |
| -------------------- | ---------------------- |
| `~/.claude/skills/`  | Claude Code            |
| `~/.copilot/skills/` | Copilot CLI, VS Code   |
| `~/.agents/skills/`  | oh-my-pi, Copilot      |

Copilot honours `XDG_CONFIG_HOME`, so `install.sh` writes to `$XDG_CONFIG_HOME/copilot/skills`
when that variable is set.

Symlinks mean one edit in this repo reaches every agent. Claude Code documents support for
symlinked skill directories and reloads them without a restart. Copilot CLI and oh-my-pi load
skills at startup, so restart those.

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

## Where skills live, per agent

Project level:

| Directory         | Claude Code | Copilot | oh-my-pi    |
| ----------------- | ----------- | ------- | ----------- |
| `.claude/skills/` | yes         | yes     | yes         |
| `.github/skills/` | no          | yes     | yes         |
| `.agents/skills/` | no          | yes     | yes, native |

Personal level:

| Directory              | Claude Code | Copilot | oh-my-pi    |
| ---------------------- | ----------- | ------- | ----------- |
| `~/.claude/skills/`    | yes         | no      | yes         |
| `~/.copilot/skills/`   | no          | yes     | no          |
| `~/.agents/skills/`    | no          | yes     | yes         |
| `~/.omp/agent/skills/` | no          | no      | yes, native |

No single personal directory covers all three, which is why the installer writes three links.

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

Public sources need no auth. To pull a skill out of a private repo, set `GITHUB_TOKEN` or
`GH_TOKEN` and `update.sh` fetches through the authenticated API instead.

## Working in this repo

`.claude/skills/unslop` is a relative symlink to `skills/unslop`, so the agents you use while
editing this repo run the skills it collects.

## Skills

| Skill    | What it does                   | From     | License |
| -------- | ------------------------------ | -------- | ------- |
| `unslop` | Cuts AI tells, adds voice back | [pstack] | MIT     |

[pstack]: https://github.com/cursor/plugins/tree/main/pstack/skills/unslop
