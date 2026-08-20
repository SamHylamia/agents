#!/usr/bin/env bash
# Link skills into the places Claude Code, GitHub Copilot, and oh-my-pi read from.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

MODE=global
PROJECT=
DRY=0
UNINSTALL=0
DUPLICATE=0
UPDATE=0

usage() {
  cat <<'EOF'
usage: install.sh [options] [skill...]

With no skill names, installs every skill under skills/.

options:
  --update, -u     fast-forward this checkout from origin before installing
  --project PATH   install into a project repo instead of your home directory
  --duplicate      project mode: write two real copies instead of a symlink
  --uninstall      remove what a matching install would have created
  --dry-run, -n    print what would happen, change nothing
  --list, -l       list collected skills and exit
  --help, -h       this text

global targets (default):
  ~/.claude/skills     Claude Code
  ~/.copilot/skills    GitHub Copilot CLI and VS Code
  ~/.agents/skills     oh-my-pi, and Copilot as a second source

project targets (--project):
  <proj>/.github/skills/<name>/   real files, committed
  <proj>/.claude/skills/<name>    relative symlink to the above
EOF
}

args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --update|-u) UPDATE=1; shift ;;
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

mapfile -t SKILLS < <(resolve_skills "${args[@]+"${args[@]}"}")

run() {
  if [ "$DRY" -eq 1 ]; then printf '%s  would: %s%s\n' "$C_DIM" "$*" "$C_OFF"; else "$@"; fi
}

# Copilot honours XDG_CONFIG_HOME, the others do not.
copilot_root="${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/copilot}"
copilot_root="${copilot_root:-$HOME/.copilot}"

# link_skill <target-dir> <skill> <link-target>
link_skill() {
  local dir="$1" name="$2" src="$3"
  local dest="$dir/$name"

  if [ "$UNINSTALL" -eq 1 ]; then
    if [ -L "$dest" ]; then
      run rm "$dest"; printf '  %sremoved%s  %s\n' "$C_GRN" "$C_OFF" "$dest"
    elif [ -e "$dest" ]; then
      warn "$dest is not a symlink, leaving it alone"
    fi
    return
  fi

  run mkdir -p "$dir"
  if [ -L "$dest" ]; then
    if [ "$(readlink "$dest")" = "$src" ]; then
      printf '  %sok%s        %s\n' "$C_DIM" "$C_OFF" "$dest"; return
    fi
    run rm "$dest"
  elif [ -e "$dest" ]; then
    warn "$dest exists and is not a symlink, skipping"; return
  fi
  run ln -s "$src" "$dest"
  printf '  %slinked%s    %s %s->%s %s\n' "$C_GRN" "$C_OFF" "$dest" "$C_DIM" "$C_OFF" "$src"
}

install_global() {
  local name="$1"
  local src="$SKILLS_DIR/$name"
  printf '%s%s%s\n' "$C_BLD" "$name" "$C_OFF"
  link_skill "$HOME/.claude/skills"  "$name" "$src"
  link_skill "$copilot_root/skills"  "$name" "$src"
  link_skill "$HOME/.agents/skills"  "$name" "$src"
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
      run rm -rf "$p"; printf '  %sremoved%s  %s\n' "$C_GRN" "$C_OFF" "$p"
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
  for s in "${SKILLS[@]}"; do install_project "$s"; done
  [ "$UNINSTALL" -eq 1 ] || printf '\n%sCommit .github/skills and .claude/skills so teammates get them.%s\n' "$C_DIM" "$C_OFF"
else
  printf 'global\n\n'
  for s in "${SKILLS[@]}"; do install_global "$s"; done
  [ "$UNINSTALL" -eq 1 ] || printf '\n%sRestart Copilot CLI and oh-my-pi to pick these up. Claude Code reloads on its own.%s\n' "$C_DIM" "$C_OFF"
fi
