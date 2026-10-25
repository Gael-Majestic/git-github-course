#!/usr/bin/env bash
# Run every lecture's demo, one after the other. Stops at the first failure.
# Usage:  bash run-all.sh            (Linux, macOS, or Git Bash on Windows)
set -euo pipefail
cd "$(dirname "$0")"
for demo in lectures/*/demo.sh; do
  printf '\n\033[1;34m######## %s\033[0m\n' "$demo"
  bash "$demo"
done
printf '\n\033[1;32mAll demos passed.\033[0m\n'
