# Shared helpers. Sourced by install.sh and update.sh.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$REPO_ROOT/skills"
SOURCES_FILE="$REPO_ROOT/sources.toml"
AGENTS_FILE="$REPO_ROOT/AGENTS.md"

if [ -t 1 ]; then
  C_DIM=$'\033[2m'; C_RED=$'\033[31m'; C_GRN=$'\033[32m'
  C_YEL=$'\033[33m'; C_BLD=$'\033[1m'; C_OFF=$'\033[0m'
else
  C_DIM=; C_RED=; C_GRN=; C_YEL=; C_BLD=; C_OFF=
fi

die()  { printf '%serror:%s %s\n' "$C_RED" "$C_OFF" "$*" >&2; exit 1; }
warn() { printf '%swarning:%s %s\n' "$C_YEL" "$C_OFF" "$*" >&2; }

# Copilot CLI's per-user config root. COPILOT_HOME is its own override and wins;
# XDG_CONFIG_HOME is honoured after it so an XDG-style home still works.
copilot_home() {
  if [ -n "${COPILOT_HOME:-}" ]; then
    printf '%s\n' "$COPILOT_HOME"
  elif [ -n "${XDG_CONFIG_HOME:-}" ]; then
    printf '%s/copilot\n' "$XDG_CONFIG_HOME"
  else
    printf '%s/.copilot\n' "$HOME"
  fi
}

# oh-my-pi's per-user agent directory, where its global AGENTS.md lives.
# `omp config path` prints it and already accounts for profiles, XDG
# relocation, and PI_CODING_AGENT_DIR, so ask omp when omp is installed.
# The fallback reimplements the default: ~/<PI_CONFIG_DIR|.omp>/agent, plus
# profiles/<name>/ when a profile is set.
omp_agent_dir() {
  local dir
  if command -v omp >/dev/null && dir="$(omp config path 2>/dev/null)" && [ -n "$dir" ]; then
    printf '%s\n' "$dir"
    return
  fi
  if [ -n "${PI_CODING_AGENT_DIR:-}" ]; then
    printf '%s\n' "$PI_CODING_AGENT_DIR"
    return
  fi
  local root="$HOME/${PI_CONFIG_DIR:-.omp}"
  local profile="${OMP_PROFILE:-${PI_PROFILE:-}}"
  case "$profile" in
    ''|default) printf '%s/agent\n' "$root" ;;
    *)          printf '%s/profiles/%s/agent\n' "$root" "$profile" ;;
  esac
}

# Upstream files this repo does not collect, matched by name at any depth.
# `agents/` holds per-vendor sidecars (openai.yaml and friends) that only the
# publishing repo's own tooling reads. update.sh strips these from what it
# fetches and excludes them from its diffs, so a skill still counts as up to
# date without them.
IGNORE_NAMES=(agents)

# Delete every ignored path inside a directory: prune_ignored <dir>
prune_ignored() {
  local dir="$1" name
  [ -d "$dir" ] || return 0
  for name in "${IGNORE_NAMES[@]}"; do
    # -depth so a matched directory goes after its own contents.
    find "$dir" -depth -name "$name" -exec rm -rf {} +
  done
}

# diff arguments that skip the ignored paths on both sides.
diff_exclude_args() {
  local name
  for name in "${IGNORE_NAMES[@]}"; do printf '%s\n%s\n' -x "$name"; done
}

# All skill directory names under skills/.
all_skills() {
  [ -d "$SKILLS_DIR" ] || return 0
  for d in "$SKILLS_DIR"/*/; do
    [ -f "${d}SKILL.md" ] || continue
    basename "$d"
  done
}

# Read one key from a sources.toml section: source_field <section> <key>
source_field() {
  [ -f "$SOURCES_FILE" ] || return 0
  awk -v want="$1" -v key="$2" '
    /^[ \t]*#/ { next }
    /^[ \t]*\[/ {
      s = $0
      sub(/^[ \t]*\[[ \t]*/, "", s); sub(/[ \t]*\][ \t]*$/, "", s)
      section = s; next
    }
    section == want && index($0, "=") {
      k = $0; sub(/=.*/, "", k); gsub(/[ \t]/, "", k)
      if (k != key) next
      v = $0; sub(/^[^=]*=[ \t]*/, "", v)
      sub(/[ \t]*$/, "", v); gsub(/^"|"$/, "", v)
      print v; exit
    }
  ' "$SOURCES_FILE"
}

# Whether a skill's local copy is an intentional fork: is_forked <skill>
# update.sh still prints its upstream diff, so drift stays visible, but never
# overwrites it, not even under --yes.
is_forked() {
  local v; v="$(source_field "$1" fork)"
  case "${v,,}" in yes|true|1) return 0 ;; *) return 1 ;; esac
}

# Resolve requested names, defaulting to every skill. Validates each exists.
resolve_skills() {
  local names=("$@") out=()
  if [ ${#names[@]} -eq 0 ]; then
    mapfile -t out < <(all_skills)
    [ ${#out[@]} -gt 0 ] || die "no skills found in $SKILLS_DIR"
  else
    for n in "${names[@]}"; do
      [ -f "$SKILLS_DIR/$n/SKILL.md" ] || die "unknown skill '$n' (no skills/$n/SKILL.md)"
      out+=("$n")
    done
  fi
  printf '%s\n' "${out[@]}"
}
