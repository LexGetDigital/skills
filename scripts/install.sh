#!/usr/bin/env bash
# install.sh — symlink skills from this repo into agent harness skill dirs.
#
# For every `skills/<name>/` directory containing a SKILL.md, creates
# `<target>/<name>` -> `<repo>/skills/<name>` (absolute) in each target
# directory. Target directories are created if missing.
#
# Idempotent: re-running changes nothing. Entries that already point into
# this repo are left alone (`OK`); anything else — real files/dirs, or
# symlinks pointing somewhere else — is skipped and never touched
# (`SKIP <path> (not ours)`).
#
# Usage:
#   scripts/install.sh [--dry-run] [--uninstall]
#
#   --dry-run     Print the actions without changing anything.
#   --uninstall   Remove only the symlinks that point into this repo.
#   -h, --help    Show this help.
#
# Targets (created if missing):
#   ~/.claude/skills  ~/.agents/skills  ~/.openclaw/skills
#
# Override the targets with SKILLS_TARGETS (colon-separated list):
#   SKILLS_TARGETS="$HOME/.config/agent-skills" scripts/install.sh
#
# Works with bash 3.2+ (macOS default) and bash 4/5 (Linux). No bashisms
# beyond what POSIX sh and early bash both provide.

set -eu

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [--dry-run] [--uninstall]

Symlinks every skills/<name>/ (containing SKILL.md) into each target
directory, creating targets if missing. Re-running is safe; entries that
are not symlinks into this repo are never touched.

Options:
  --dry-run     Print the actions without changing anything.
  --uninstall   Remove only the symlinks that point into this repo.
  -h, --help    Show this help.

Targets (created if missing):
  ~/.claude/skills  ~/.agents/skills  ~/.openclaw/skills
Override with SKILLS_TARGETS (colon-separated list).
EOF
}

repo_root="$(cd "$(dirname "$0")/.." && pwd -P)"
skills_root="$repo_root/skills"

dry_run=0
mode="install"

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run)   dry_run=1 ;;
    --uninstall) mode="uninstall" ;;
    -h|--help)   usage; exit 0 ;;
    *)
      echo "install.sh: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

if [ ! -d "$skills_root" ]; then
  echo "install.sh: no skills/ directory at $repo_root" >&2
  exit 1
fi

# --- path helpers ---------------------------------------------------------

# normalize_path <path> — print an absolute path with '.' and '..' segments
# removed. Splits on '/', so path components must not contain '/' (they
# never do by definition). Used only for symlink-target bookkeeping.
normalize_path() {
  np_in="$1"
  np_out=""
  np_old_ifs="$IFS"
  IFS='/'
  for np_seg in $np_in; do
    case "$np_seg" in
      ''|.) ;;
      ..)  np_out="${np_out%/*}" ;;
      *)   np_out="$np_out/$np_seg" ;;
    esac
  done
  IFS="$np_old_ifs"
  [ -n "$np_out" ] || np_out="/"
  printf '%s\n' "$np_out"
}

# resolve_link <symlink> — print the absolute, normalized target of the
# symlink. Works even for broken symlinks (only reads the link itself).
resolve_link() {
  rl_link="$1"
  rl_tgt="$(readlink "$rl_link")"
  rl_parent="$(cd "$(dirname "$rl_link")" && pwd -P)"
  case "$rl_tgt" in
    /*) rl_resolved="$rl_tgt" ;;
    *)  rl_resolved="$rl_parent/$rl_tgt" ;;
  esac
  normalize_path "$rl_resolved"
}

# link_is_ours <symlink> — exit 0 if the symlink resolves into this repo.
link_is_ours() {
  case "$(resolve_link "$1")" in
    "$repo_root"/*) return 0 ;;
    *)              return 1 ;;
  esac
}

# --- actions --------------------------------------------------------------

# install_target <dir> — link every skill into <dir>.
install_target() {
  it_dir="$1"

  for it_skill_dir in "$skills_root"/*/; do
    [ -d "$it_skill_dir" ] || continue
    [ -f "${it_skill_dir}SKILL.md" ] || continue

    it_name="$(basename "$it_skill_dir")"
    it_desired="$skills_root/$it_name"
    it_link="$it_dir/$it_name"

    if [ -L "$it_link" ]; then
      if [ "$(readlink "$it_link")" = "$it_desired" ]; then
        echo "OK $it_link (already linked)"
        continue
      fi
      if link_is_ours "$it_link"; then
        : # ours, but pointing elsewhere: re-link below
      else
        echo "SKIP $it_link (not ours)"
        continue
      fi
    elif [ -e "$it_link" ]; then
      # Real file or directory we did not create: never touch it.
      echo "SKIP $it_link (not ours)"
      continue
    fi

    if [ "$dry_run" -eq 1 ]; then
      echo "LINK $it_link -> $it_desired"
      continue
    fi

    # Fresh link, or replacing one of ours that pointed elsewhere.
    if [ -L "$it_link" ]; then
      rm -f "$it_link"
    fi
    mkdir -p "$it_dir"
    ln -s "$it_desired" "$it_link"
    echo "LINK $it_link -> $it_desired"
  done
}

# uninstall_target <dir> — remove only symlinks that point into this repo.
uninstall_target() {
  ut_dir="$1"
  [ -d "$ut_dir" ] || return 0

  for ut_skill_dir in "$skills_root"/*/; do
    [ -d "$ut_skill_dir" ] || continue
    ut_name="$(basename "$ut_skill_dir")"
    ut_link="$ut_dir/$ut_name"

    [ -L "$ut_link" ] || continue

    if link_is_ours "$ut_link"; then
      if [ "$dry_run" -eq 0 ]; then
        rm -f "$ut_link"
      fi
      echo "UNLINK $ut_link"
    else
      echo "SKIP $ut_link (not ours)"
    fi
  done
}

# process_target <dir> — expand a leading ~ and dispatch on mode.
process_target() {
  pt_dir="$1"
  pt_tilde='~'
  case "$pt_dir" in
    "$pt_tilde")     pt_dir="$HOME" ;;
    "$pt_tilde"/*)   pt_dir="$HOME/${pt_dir#"$pt_tilde"/}" ;;
  esac
  if [ "$mode" = "uninstall" ]; then
    uninstall_target "$pt_dir"
  else
    install_target "$pt_dir"
  fi
}

# --- main -----------------------------------------------------------------

: "${HOME:?install.sh: HOME is not set (set SKILLS_TARGETS to override targets)}"

default_targets="$HOME/.claude/skills:$HOME/.agents/skills:$HOME/.openclaw/skills"
targets="${SKILLS_TARGETS:-$default_targets}"

# Iterate the colon-separated target list without word-splitting the whole
# string, so target paths may contain spaces.
targets_rest="$targets"
while :; do
  case "$targets_rest" in
    *:*)
      targets_cur="${targets_rest%%:*}"
      targets_rest="${targets_rest#*:}"
      ;;
    *)
      targets_cur="$targets_rest"
      targets_rest=""
      ;;
  esac
  if [ -n "$targets_cur" ]; then
    process_target "$targets_cur"
  fi
  [ -n "$targets_rest" ] || break
done

exit 0
