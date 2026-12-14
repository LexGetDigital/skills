#!/usr/bin/env bash
# Validate the skills repo: frontmatter, SPEC.md presence, symlink projections,
# and a secret scan. Exits non-zero on any failure.
set -euo pipefail

cd "$(dirname "$0")/.."

failures=0
err() { echo "FAIL: $*" >&2; failures=$((failures + 1)); }
ok()  { echo "ok:   $*"; }

echo "== skill validation =="

skill_count=0
for dir in skills/*/; do
  [ -d "$dir" ] || continue
  skill_count=$((skill_count + 1))
  name="$(basename "$dir")"
  skill_file="${dir}SKILL.md"

  if [ ! -f "$skill_file" ]; then
    err "${dir}: missing SKILL.md"
    continue
  fi

  # Extract YAML frontmatter (lines between the first two '---' lines).
  fm="$(awk 'NR==1 && $0=="---" {infm=1; next} infm && $0=="---" {exit} infm {print}' "$skill_file")"
  if [ -z "$fm" ]; then
    err "$skill_file: missing or empty YAML frontmatter"
    continue
  fi

  fname="$(printf '%s\n' "$fm" | sed -n 's/^name:[[:space:]]*//p')"
  fdesc="$(printf '%s\n' "$fm" | sed -n 's/^description:[[:space:]]*//p')"

  if [ -z "$fname" ]; then
    err "$skill_file: frontmatter missing 'name'"
  elif [ "$fname" != "$name" ]; then
    err "$skill_file: frontmatter name '$fname' does not match directory name '$name'"
  else
    ok "$skill_file: name matches directory ('$name')"
  fi

  if [ -z "$fdesc" ]; then
    err "$skill_file: frontmatter missing 'description'"
  else
    ok "$skill_file: description present"
  fi

  if [ ! -f "${dir}SPEC.md" ]; then
    err "${dir}: missing SPEC.md (every skill needs a spec with evals)"
  else
    ok "${dir}: SPEC.md present"
  fi
done

if [ "$skill_count" -eq 0 ]; then
  err "skills/ contains no skill directories"
fi

echo "== symlink projections =="

check_link() {
  local path="$1" expected="$2"
  if [ ! -L "$path" ]; then
    err "$path: not a symlink (expected -> $expected)"
    return
  fi
  local actual
  actual="$(readlink "$path")"
  if [ "$actual" = "$expected" ]; then
    ok "$path -> $expected (relative)"
  else
    err "$path: points to '$actual', expected relative '$expected'"
  fi
  if [ -e "$path" ]; then
    ok "$path: resolves"
  else
    err "$path: broken symlink"
  fi
}

check_link CLAUDE.md AGENTS.md
check_link .agents/skills ../skills
check_link .claude/skills ../skills

echo "== install.sh tests =="

if ./scripts/test-install.sh; then
  ok "test-install.sh passed"
else
  err "test-install.sh failed"
fi

echo "== secret scan =="

if command -v gitleaks >/dev/null 2>&1; then
  echo "using gitleaks ($(gitleaks version 2>/dev/null || echo unknown version))"
  if gitleaks detect --source . --no-git --redact; then
    ok "gitleaks: no secrets found"
  else
    err "gitleaks: secret(s) found (see output above)"
  fi
else
  echo "gitleaks not found; falling back to grep patterns"
  patterns='ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{22,}|AKIA[0-9A-Z]{16}|sk-ant-[A-Za-z0-9_-]{20,}|sk-[A-Za-z0-9]{32,}|xox[baprs]-[A-Za-z0-9-]{10,}|glpat-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
  hits="$(grep -rInE "$patterns" --exclude-dir=.git . || true)"
  if [ -n "$hits" ]; then
    err "possible secret(s) found:"
    printf '%s\n' "$hits" >&2
  else
    ok "grep scan: no common token patterns found"
  fi
fi

echo
if [ "$failures" -gt 0 ]; then
  echo "check.sh: $failures failure(s)" >&2
  exit 1
fi
echo "check.sh: all checks passed"
