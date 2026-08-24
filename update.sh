#!/usr/bin/env bash
# Re-fetch skills from upstream, show what changed, apply on confirmation.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

CHECK=0
YES=0

usage() {
  cat <<'EOF'
usage: update.sh [options] [skill...]

With no skill names, checks every skill listed in sources.toml.

options:
  --check, -c   show diffs only, never write
  --yes, -y     apply every change without asking (forks excepted)
  --help, -h    this text
EOF
}

args=()
while [ $# -gt 0 ]; do
  case "$1" in
    --check|-c) CHECK=1; shift ;;
    --yes|-y)   YES=1; shift ;;
    --help|-h)  usage; exit 0 ;;
    -*)         die "unknown option '$1' (try --help)" ;;
    *)          args+=("$1"); shift ;;
  esac
done

command -v curl >/dev/null || die "curl is required"
command -v tar  >/dev/null || die "tar is required"

mapfile -t DIFF_EXCLUDE < <(diff_exclude_args)

mapfile -t SKILLS < <(resolve_skills "${args[@]+"${args[@]}"}")

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

changed=0
skipped=0
applied=0
forked=0

fetch_upstream() {
  # fetch_upstream <url> <ref> <path> <destdir>
  local url="$1" ref="$2" path="$3" dest="$4"
  local slug tarball extract
  slug="${url#*://github.com/}"; slug="${slug%.git}"; slug="${slug%/}"
  [ "$slug" != "$url" ] || { warn "only github.com urls are supported: $url"; return 1; }

  tarball="$WORK/$(echo "$slug$ref" | tr -c 'a-zA-Z0-9' '-').tar.gz"
  extract="${tarball%.tar.gz}.d"

  if [ ! -f "$tarball" ]; then
    # A private source repo needs a token; codeload has no auth, the API does.
    local tok="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
    if [ -n "$tok" ]; then
      curl -fsSL -H "Authorization: Bearer $tok" -H "Accept: application/vnd.github+json" \
        "https://api.github.com/repos/$slug/tarball/$ref" -o "$tarball" \
        || { warn "could not download $slug @ $ref"; return 1; }
    else
      curl -fsSL "https://codeload.github.com/$slug/tar.gz/$ref" -o "$tarball" \
        || { warn "could not download $slug @ $ref (private? set GITHUB_TOKEN)"; return 1; }
    fi
    mkdir -p "$extract"
    tar -xzf "$tarball" -C "$extract" --strip-components=1
  fi

  [ -d "$extract/$path" ] || { warn "path '$path' not found in $slug @ $ref"; return 1; }
  rm -rf "$dest"; cp -R "$extract/$path" "$dest"
  prune_ignored "$dest"
}

for name in "${SKILLS[@]}"; do
  url="$(source_field "$name" url)"
  if [ -z "$url" ]; then
    printf '%s%s%s  %sno entry in sources.toml, skipping%s\n' "$C_BLD" "$name" "$C_OFF" "$C_DIM" "$C_OFF"
    skipped=$((skipped + 1)); continue
  fi
  ref="$(source_field "$name" ref)";   ref="${ref:-main}"
  path="$(source_field "$name" path)"; path="${path:-skills/$name}"

  printf '%s%s%s %s%s @ %s%s\n' "$C_BLD" "$name" "$C_OFF" "$C_DIM" "$url" "$ref" "$C_OFF"

  new="$WORK/upstream/$name"
  mkdir -p "$WORK/upstream" "$WORK/local"
  fetch_upstream "$url" "$ref" "$path" "$new" || { skipped=$((skipped + 1)); continue; }

  if diff -ru "${DIFF_EXCLUDE[@]}" "$SKILLS_DIR/$name" "$new" >/dev/null 2>&1; then
    printf '  %sup to date%s\n' "$C_DIM" "$C_OFF"; continue
  fi

  changed=$((changed + 1))
  rm -rf "$WORK/local/$name"; cp -R "$SKILLS_DIR/$name" "$WORK/local/$name"
  ( cd "$WORK" && diff -ru --color=auto "${DIFF_EXCLUDE[@]}" "local/$name" "upstream/$name" ) || true

  if is_forked "$name"; then
    printf '  %sforked, keeping local%s %s(take anything you want from that diff by hand)%s\n' \
      "$C_YEL" "$C_OFF" "$C_DIM" "$C_OFF"
    forked=$((forked + 1)); continue
  fi

  if [ "$CHECK" -eq 1 ]; then continue; fi

  if [ "$YES" -eq 0 ]; then
    if [ ! -t 0 ]; then
      warn "not a terminal, leaving $name unchanged (use --yes)"; continue
    fi
    read -r -p "  apply upstream version of '$name'? [y/N] " reply
    case "$reply" in [yY]*) ;; *) printf '  %skept local%s\n' "$C_DIM" "$C_OFF"; continue ;; esac
  fi

  rm -rf "${SKILLS_DIR:?}/$name"
  cp -R "$new" "$SKILLS_DIR/$name"
  applied=$((applied + 1))
  printf '  %supdated%s\n' "$C_GRN" "$C_OFF"
done

printf '\n%d changed, %d applied, %d forked, %d skipped\n' "$changed" "$applied" "$forked" "$skipped"
[ "$applied" -eq 0 ] || printf '%sSymlinked installs pick this up already. Re-run install.sh --project for vendored copies.%s\n' "$C_DIM" "$C_OFF"
