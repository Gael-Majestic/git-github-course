#!/usr/bin/env bash
# Shared helpers for every lecture's demo.sh.
#
# Each demo creates a throwaway sandbox, runs the Git commands the lecture teaches, prints each command
# and its output (as if you had typed it), and checks that the result is what the lecture says.
#
# Safety: HOME points into the sandbox, so the demos never read or change your own Git settings,
# and everything is deleted at the end.

set -euo pipefail

# ------------------------------------------------------------------ the sandbox
SANDBOX="$(mktemp -d)"
export HOME="$SANDBOX/home" # git config --global now writes inside the sandbox
export GIT_CONFIG_NOSYSTEM=1 # ignore the machine-wide config too
mkdir -p "$HOME"
cleanup() { rm -rf "$SANDBOX"; }
trap cleanup EXIT

# A fixed identity and fixed dates make the output (and even the commit ids) the same on every run.
git config --global user.name "Demo Student"
git config --global user.email "student@example.com"
git config --global init.defaultBranch main
git config --global core.autocrlf false
git config --global advice.detachedHead false
export GIT_AUTHOR_DATE="2026-10-25T10:00:00+02:00"
export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"

# tick: move the fake clock forward one minute, so commits get different times
tick() {
  local minute=${TICK:-0}
  TICK=$((minute + 1))
  GIT_AUTHOR_DATE="2026-10-25T10:$(printf '%02d' "$TICK"):00+02:00"
  GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
  export TICK GIT_AUTHOR_DATE GIT_COMMITTER_DATE
}

# ------------------------------------------------------------------ output
step() { printf '\n\033[1m== %s\033[0m\n' "$*"; }
note() { printf '   %s\n' "$*"; }
pass() { printf '   \033[32mPASS\033[0m %s\n' "$*"; }
fail() {
  printf '   \033[31mFAIL\033[0m %s\n' "$*" >&2
  exit 1
}

# run <command line>: print it like a terminal prompt, then run it (pipes and quotes allowed)
run() {
  printf '\033[36m$ %s\033[0m\n' "$*"
  eval "$*" 2>&1 | sed 's/^/  /'
}

# run_fails <command line>: like run, for a command the lecture EXPECTS to fail (e.g. a merge conflict)
run_fails() {
  printf '\033[36m$ %s\033[0m\n' "$*"
  if eval "$*" >"$SANDBOX/.out" 2>&1; then
    sed 's/^/  /' "$SANDBOX/.out"
    fail "expected this command to fail: $*"
  fi
  sed 's/^/  /' "$SANDBOX/.out"
}

# ------------------------------------------------------------------ checks
assert_eq() { # <actual> <expected> <description>
  if [[ "$1" == "$2" ]]; then pass "$3"; else fail "$3 (expected '$2', got '$1')"; fi
}
assert_contains() { # <haystack> <needle> <description>
  if [[ "$1" == *"$2"* ]]; then pass "$3"; else fail "$3 (expected to find '$2' in: $1)"; fi
}
assert_not_contains() { # <haystack> <needle> <description>
  if [[ "$1" != *"$2"* ]]; then pass "$3"; else fail "$3 (did not expect '$2' in: $1)"; fi
}
assert_true() { # <description> <command...>
  local description=$1
  shift
  if "$@" >/dev/null 2>&1; then pass "$description"; else fail "$description"; fi
}
assert_fails() { # <description> <command...>
  local description=$1
  shift
  if "$@" >/dev/null 2>&1; then fail "$description (the command succeeded)"; else pass "$description"; fi
}

# new_repo <name>: create an empty repository in the sandbox and cd into it
new_repo() {
  mkdir -p "$SANDBOX/$1"
  cd "$SANDBOX/$1" || exit 1
  git init -q
}

# commit_file <file> <content> <message>: write a file and commit it (a quick way to build history)
commit_file() {
  printf '%s\n' "$2" >"$1"
  git add "$1"
  tick
  git commit -q -m "$3"
}

finish() { printf '\n\033[32m%s: all checks passed\033[0m\n' "$1"; }
