#!/usr/bin/env bash
# Link AGENTS.md and skills into the places Claude Code, GitHub Copilot, and
# oh-my-pi read from.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

MODE=global
PROJECT=
DRY=0
UNINSTALL=0
DUPLICATE=0
UPDATE=0
DO_SKILLS=1
DO_AGENTS=1

usage() {
  cat <<'EOF'
usage: install.sh [options] [skill...]

With no skill names, installs AGENTS.md and every skill under skills/.
Naming skills installs only those, leaving AGENTS.md alone.

options:
  --update, -u     fast-forward this checkout from origin before installing
  --agents-only    install AGENTS.md, no skills
  --skills-only    install skills, leave AGENTS.md alone
  --project PATH   install into a project repo instead of your home directory
  --duplicate      project mode: write two real copies instead of a symlink
  --uninstall      remove what a matching install would have created
  --dry-run, -n    print what would happen, change nothing
  --list, -l       list collected skills and exit
  --help, -h       this text

global targets (default):
  ~/.claude/CLAUDE.md                   Claude Code       <- AGENTS.md
  ~/.copilot/copilot-instructions.md    Copilot           <- AGENTS.md
  ~/.omp/agent/AGENTS.md                oh-my-pi          <- AGENTS.md
  ~/.claude/skills                      Claude Code
  ~/.copilot/skills                     Copilot
  ~/.omp/agent/skills                   oh-my-pi

project targets (--project):
  <proj>/.github/skills/<name>/   real files, committed
  <proj>/.claude/skills/<name>    relative symlink to the above

AGENTS.md is personal, so project mode never writes it.
EOF
}

args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --update|-u) UPDATE=1; shift ;;
    --agents-only) DO_SKILLS=0; shift ;;
    --skills-only) DO_AGENTS=0; shift ;;
    --project)   PROJECT="${2:-}"; MODE=project; [ -n "$PROJECT" ] || die "--project needs a path"; shift 2 ;;
    --duplicate) DUPLICATE=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --dry-run|-n) DRY=1; shift ;;
    --list|-l)   all_skills; exit 0 ;;
    --help|-h)   usage; exit 0 ;;
    -*)          die "unknown option '$1' (try --help)" ;;
    *)           args+=("$1"); shift ;;
  esac
done

[ "$DO_SKILLS" -eq 1 ] || [ "$DO_AGENTS" -eq 1 ] || die "--agents-only and --skills-only cancel each other out"

# Naming skills is a request for those skills, not for the instruction file.
[ ${#args[@]} -eq 0 ] || DO_AGENTS=0

# Never discard local edits: this checkout is also where skills get authored.
update_checkout() {
  command -v git >/dev/null || die "--update needs git"
  [ -d "$REPO_ROOT/.git" ] || die "$REPO_ROOT is not a git checkout"

  if [ -n "$(git -C "$REPO_ROOT" status --porcelain)" ]; then
    warn "uncommitted changes in $REPO_ROOT, leaving the checkout as it is"
    return
  fi

  local branch
  branch="$(git -C "$REPO_ROOT" rev-parse --abbrev-ref HEAD)"
  if [ "$branch" = HEAD ]; then
    warn "detached HEAD, leaving the checkout as it is"
    return
  fi

  if ! git -C "$REPO_ROOT" fetch --quiet origin "$branch" 2>/dev/null; then
    warn "could not reach origin, installing what is on disk"
    return
  fi
  git -C "$REPO_ROOT" merge --ff-only --quiet FETCH_HEAD \
    || die "cannot fast-forward $branch, resolve it by hand"
  printf 'updated to %s\n\n' "$(git -C "$REPO_ROOT" log --oneline -1)"
}

[ "$UPDATE" -eq 0 ] || update_checkout

SKILLS=()
if [ "$DO_SKILLS" -eq 1 ]; then
  mapfile -t SKILLS < <(resolve_skills "${args[@]+"${args[@]}"}")
fi

run() {
  if [ "$DRY" -eq 1 ]; then printf '%s  would: %s%s\n' "$C_DIM" "$*" "$C_OFF"; else "$@"; fi
}

copilot_root="$(copilot_home)"
omp_root="$(omp_agent_dir)"

# True when <dest> is a symlink this repo may take over: it already points at
# <src>, or it resolves inside this checkout, or it dangles. A dangling link is
# what a renamed or moved clone leaves behind, so claiming it is the point. A
# live link to anything else is somebody else's, and we leave it alone.
replaceable() {
  local dest="$1" src="${2:-}" target
  [ -L "$dest" ] || return 1
  [ "$(readlink "$dest")" != "$src" ] || return 0
  [ -e "$dest" ] || return 0
  target="$(readlink -f "$dest" 2>/dev/null)" || return 1
  case "$target" in "$REPO_ROOT"/*) return 0 ;; *) return 1 ;; esac
}

# True when <dest> is a symlink whose target names this checkout, resolved or
# not. Stricter than replaceable(): a dangling link to somebody else's path is
# not ours to delete.
from_this_repo() {
  local dest="$1" raw target
  [ -L "$dest" ] || return 1
  raw="$(readlink "$dest")"
  case "$raw" in "$REPO_ROOT"/*) return 0 ;; esac
  target="$(readlink -f "$dest" 2>/dev/null)" || return 1
  case "$target" in "$REPO_ROOT"/*) return 0 ;; *) return 1 ;; esac
}

# link_path <dest> <src>
link_path() {
  local dest="$1" src="$2"

  if [ "$UNINSTALL" -eq 1 ]; then
    if replaceable "$dest" "$src"; then
      run rm "$dest"; printf '  %sremoved%s   %s\n' "$C_GRN" "$C_OFF" "$dest"
    elif [ -L "$dest" ]; then
      warn "$dest points somewhere else, leaving it alone"
    elif [ -e "$dest" ]; then
      warn "$dest is not a symlink, leaving it alone"
    fi
    return
  fi

  run mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ]; then
    if [ "$(readlink "$dest")" = "$src" ]; then
      printf '  %sok%s        %s\n' "$C_DIM" "$C_OFF" "$dest"; return
    fi
    if ! replaceable "$dest" "$src"; then
      warn "$dest points somewhere else, skipping"; return
    fi
    run rm "$dest"
  elif [ -e "$dest" ]; then
    warn "$dest exists and is not a symlink, skipping"; return
  fi
  run ln -s "$src" "$dest"
  printf '  %slinked%s    %s %s->%s %s\n' "$C_GRN" "$C_OFF" "$dest" "$C_DIM" "$C_OFF" "$src"
}

# Each agent reads a different filename, so the same AGENTS.md gets three names.
# oh-my-pi keeps exactly one user-level context file and the highest-priority
# provider wins, so its own path has to be the one we write: anything else it
# reads is shadowed by ~/.claude/CLAUDE.md.
install_agents_md() {
  [ -f "$AGENTS_FILE" ] || die "no AGENTS.md in $REPO_ROOT"
  printf '%sAGENTS.md%s\n' "$C_BLD" "$C_OFF"
  link_path "$HOME/.claude/CLAUDE.md"                "$AGENTS_FILE"
  link_path "$copilot_root/copilot-instructions.md"  "$AGENTS_FILE"
  link_path "$omp_root/AGENTS.md"                    "$AGENTS_FILE"
}

install_global() {
  local name="$1"
  local src="$SKILLS_DIR/$name"
  printf '%s%s%s\n' "$C_BLD" "$name" "$C_OFF"
  link_path "$HOME/.claude/skills/$name"  "$src"
  link_path "$copilot_root/skills/$name"  "$src"
  link_path "$omp_root/skills/$name"      "$src"
}

# Earlier versions aimed at ~/.agents for oh-my-pi, which reads it but ranks it
# below ~/.claude, which was already linked, so it never won. Drop the links we left
# there, and the directories once they are empty. Only our own links go: a
# broken link to somewhere else still belongs to whoever made it.
prune_legacy() {
  local p
  for p in "$HOME/.agents/AGENTS.md" "$HOME/.agents/skills"/*; do
    [ -L "$p" ] || continue
    if from_this_repo "$p"; then
      run rm "$p"; printf '  %spruned%s    %s\n' "$C_YEL" "$C_OFF" "$p"
    else
      warn "$p is not ours, leaving it alone"
    fi
  done
  run rmdir "$HOME/.agents/skills" "$HOME/.agents" 2>/dev/null || true
}

install_project() {
  local name="$1"
  local src="$SKILLS_DIR/$name"
  local gh="$PROJECT/.github/skills/$name"
  local cc="$PROJECT/.claude/skills/$name"
  printf '%s%s%s\n' "$C_BLD" "$name" "$C_OFF"

  if [ "$UNINSTALL" -eq 1 ]; then
    for p in "$gh" "$cc"; do
      [ -e "$p" ] || [ -L "$p" ] || continue
      run rm -rf "$p"; printf '  %sremoved%s   %s\n' "$C_GRN" "$C_OFF" "$p"
    done
    return
  fi

  run mkdir -p "$(dirname "$gh")"
  run rm -rf "$gh"
  run cp -R "$src" "$gh"
  printf '  %scopied%s    %s\n' "$C_GRN" "$C_OFF" "$gh"

  run mkdir -p "$(dirname "$cc")"
  run rm -rf "$cc"
  if [ "$DUPLICATE" -eq 1 ]; then
    run cp -R "$src" "$cc"
    printf '  %scopied%s    %s\n' "$C_GRN" "$C_OFF" "$cc"
  else
    run ln -s "../../.github/skills/$name" "$cc"
    printf '  %slinked%s    %s %s-> ../../.github/skills/%s%s\n' \
      "$C_GRN" "$C_OFF" "$cc" "$C_DIM" "$name" "$C_OFF"
  fi
}

if [ "$MODE" = project ]; then
  [ -d "$PROJECT" ] || die "no such directory: $PROJECT"
  PROJECT="$(cd "$PROJECT" && pwd)"
  printf 'project %s\n\n' "$PROJECT"
  if [ "$DO_SKILLS" -eq 0 ]; then
    die "AGENTS.md is personal, so --agents-only has nothing to do in project mode"
  fi
  [ "$DO_AGENTS" -eq 0 ] || printf '%sAGENTS.md is personal, skipping it here.%s\n\n' "$C_DIM" "$C_OFF"
  for s in "${SKILLS[@]}"; do install_project "$s"; done
  [ "$UNINSTALL" -eq 1 ] || printf '\n%sCommit .github/skills and .claude/skills so teammates get them.%s\n' "$C_DIM" "$C_OFF"
else
  printf 'global\n\n'
  [ "$DO_AGENTS" -eq 0 ] || install_agents_md
  for s in "${SKILLS[@]+"${SKILLS[@]}"}"; do install_global "$s"; done
  prune_legacy
  [ "$UNINSTALL" -eq 1 ] || printf '\n%sRestart Copilot CLI and oh-my-pi to pick these up. Claude Code reloads on its own.%s\n' "$C_DIM" "$C_OFF"
fi
