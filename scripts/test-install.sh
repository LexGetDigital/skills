#!/usr/bin/env bash
# test-install.sh — tests for scripts/install.sh.
#
# Runs the installer against throwaway HOMEs created with `mktemp -d` and
# asserts install/uninstall/dry-run behavior. NEVER touches the real
# ~/.claude, ~/.agents, or ~/.openclaw. Exits non-zero on any failure.

set -eu

cd "$(dirname "$0")/.."
repo_root="$(pwd -P)"
install_script="$repo_root/scripts/install.sh"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

failures=0
ok()   { echo "ok:   $*"; }
fail() { echo "FAIL: $*" >&2; failures=$((failures + 1)); }

# run_install <logfile> [installer args...] — run against a fresh-ish HOME
# passed via HOME_ENV (caller exports HOME before calling).
show_log() {
  # Indented copy of installer output, for evidence.
  sed 's/^/    | /' "$1"
}

# List of skill names that must be linked.
skill_names=""
for d in "$repo_root"/skills/*/; do
  [ -d "$d" ] || continue
  [ -f "${d}SKILL.md" ] || continue
  skill_names="$skill_names $(basename "$d")"
done
if [ -z "$skill_names" ]; then
  echo "FAIL: no skills found under $repo_root/skills" >&2
  exit 1
fi

assert_linked() { # <link-path> — symlink exists and points into the repo
  al_link="$1"
  al_name="$(basename "$al_link")"
  if [ -L "$al_link" ] && [ "$(readlink "$al_link")" = "$repo_root/skills/$al_name" ]; then
    ok "$al_link -> $repo_root/skills/$al_name"
  else
    fail "$al_link is not a symlink into $repo_root/skills/$al_name"
  fi
}

# --- scenario A: fresh HOME — first run links everything, second run is OK --

echo "== scenario A: fresh HOME (link everything, then idempotent) =="
home_a="$tmp/home-a"
mkdir -p "$home_a"

HOME="$home_a" "$install_script" > "$tmp/run1.log" 2>&1
show_log "$tmp/run1.log"
for t in .claude .agents .openclaw; do
  for name in $skill_names; do
    assert_linked "$home_a/$t/skills/$name"
  done
done

HOME="$home_a" "$install_script" > "$tmp/run2.log" 2>&1
show_log "$tmp/run2.log"
if [ -s "$tmp/run2.log" ] && ! grep -qv '^OK ' "$tmp/run2.log"; then
  ok "second run prints only OK lines"
else
  fail "second run did not print only OK lines:"
  sed 's/^/    | /' "$tmp/run2.log" >&2
fi

# --- scenario B: pre-existing foreign entries — skip, never touch ----------

echo "== scenario B: pre-existing real dir and foreign symlink =="
home_b="$tmp/home-b"
mkdir -p "$home_b/.claude/skills/prove-it-works"
echo "precious user content" > "$home_b/.claude/skills/prove-it-works/keep.txt"
mkdir -p "$home_b/.agents/skills"
ln -s /usr/share "$home_b/.agents/skills/prove-it-works" # symlink, not ours

HOME="$home_b" "$install_script" > "$tmp/run3.log" 2>&1
show_log "$tmp/run3.log"

if grep -q "^SKIP $home_b/.claude/skills/prove-it-works (not ours)" "$tmp/run3.log"; then
  ok "real dir reported as SKIP (not ours)"
else
  fail "real dir was not reported as SKIP"
fi
if grep -q "^SKIP $home_b/.agents/skills/prove-it-works (not ours)" "$tmp/run3.log"; then
  ok "foreign symlink reported as SKIP (not ours)"
else
  fail "foreign symlink was not reported as SKIP"
fi

if [ -d "$home_b/.claude/skills/prove-it-works" ] \
  && [ ! -L "$home_b/.claude/skills/prove-it-works" ] \
  && [ "$(cat "$home_b/.claude/skills/prove-it-works/keep.txt")" = "precious user content" ]; then
  ok "pre-existing real dir untouched"
else
  fail "pre-existing real dir was modified"
fi
if [ -L "$home_b/.agents/skills/prove-it-works" ] \
  && [ "$(readlink "$home_b/.agents/skills/prove-it-works")" = "/usr/share" ]; then
  ok "foreign symlink untouched"
else
  fail "foreign symlink was modified"
fi
# Ours in the other targets were still linked.
assert_linked "$home_b/.openclaw/skills/prove-it-works"

# --- scenario C: --uninstall removes only our symlinks ---------------------

echo "== scenario C: --uninstall =="
HOME="$home_b" "$install_script" --uninstall > "$tmp/run4.log" 2>&1
show_log "$tmp/run4.log"

if [ -d "$home_b/.claude/skills/prove-it-works" ] \
  && [ ! -L "$home_b/.claude/skills/prove-it-works" ] \
  && [ "$(cat "$home_b/.claude/skills/prove-it-works/keep.txt")" = "precious user content" ]; then
  ok "--uninstall left the pre-existing real dir in place"
else
  fail "--uninstall touched the pre-existing real dir"
fi
if [ -L "$home_b/.agents/skills/prove-it-works" ] \
  && [ "$(readlink "$home_b/.agents/skills/prove-it-works")" = "/usr/share" ]; then
  ok "--uninstall left the foreign symlink in place"
else
  fail "--uninstall touched the foreign symlink"
fi
if [ ! -e "$home_b/.openclaw/skills/prove-it-works" ] \
  && [ ! -L "$home_b/.openclaw/skills/prove-it-works" ]; then
  ok "--uninstall removed the symlink that pointed into the repo"
else
  fail "--uninstall did not remove our symlink"
fi

# --- scenario D: --dry-run changes nothing ---------------------------------

echo "== scenario D: --dry-run =="
home_d="$tmp/home-d"
mkdir -p "$home_d"
HOME="$home_d" "$install_script" --dry-run > "$tmp/run5.log" 2>&1
show_log "$tmp/run5.log"
if grep -q '^LINK ' "$tmp/run5.log"; then
  ok "--dry-run printed LINK actions"
else
  fail "--dry-run printed no LINK actions"
fi
if [ ! -e "$home_d/.claude" ] && [ ! -e "$home_d/.agents" ] && [ ! -e "$home_d/.openclaw" ]; then
  ok "--dry-run created nothing"
else
  fail "--dry-run changed the filesystem"
fi

# --- scenario E: SKILLS_TARGETS override ------------------------------------

echo "== scenario E: SKILLS_TARGETS override =="
home_e="$tmp/home-e"
mkdir -p "$home_e"
SKILLS_TARGETS="$home_e/custom-one:$home_e/custom two" HOME="$home_e" \
  "$install_script" > "$tmp/run6.log" 2>&1
show_log "$tmp/run6.log"
for name in $skill_names; do
  assert_linked "$home_e/custom-one/$name"
  assert_linked "$home_e/custom two/$name"
done
if [ ! -e "$home_e/.claude" ]; then
  ok "default targets untouched when SKILLS_TARGETS is set"
else
  fail "default target created despite SKILLS_TARGETS override"
fi

echo
if [ "$failures" -gt 0 ]; then
  echo "test-install.sh: $failures failure(s)" >&2
  exit 1
fi
echo "test-install.sh: all tests passed"
