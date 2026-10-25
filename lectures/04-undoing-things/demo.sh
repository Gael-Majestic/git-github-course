#!/usr/bin/env bash
# Lecture 4 demo: restore, amend, revert, the three resets, clean, and recovering with the reflog.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

new_repo notes
commit_file todo.txt "buy milk" "Add a to-do list"

step "git restore: throw away an edit that was never staged"
echo "something I regret" >>todo.txt
run git status --short
run git restore todo.txt
assert_eq "$(cat todo.txt)" "buy milk" "the file is back to the committed version"

step "git restore --staged: unstage, but keep the edit"
echo "call the bank" >>todo.txt
git add todo.txt
run git status --short
run git restore --staged todo.txt
run git status --short
assert_eq "$(git status --short)" " M todo.txt" "no longer staged, still modified"
assert_contains "$(cat todo.txt)" "call the bank" "the edit itself is kept"

step "git commit --amend: fix the last commit before pushing"
git add todo.txt
tick
git commit -q -m "Add a bank reminderr"
before=$(git rev-parse --short HEAD)
echo "notes for the bank call" >bank.txt
git add bank.txt
run git commit --amend -m "'Add a bank reminder'"
after=$(git rev-parse --short HEAD)
run git log --oneline
assert_eq "$(git log -1 --format=%s)" "Add a bank reminder" "the message is fixed"
assert_contains "$(git show --name-only --format= HEAD)" "bank.txt" "the forgotten file is now in the commit"
assert_eq "$(git rev-list --count HEAD)" "2" "still two commits: the last one was REPLACED"
if [[ "$before" != "$after" ]]; then pass "the amended commit has a new id ($before -> $after)"; else fail "amend kept the same id"; fi

step "git revert: undo a shared commit by adding its opposite"
commit_file config.txt "debug=false" "Add the config"
commit_file config.txt "debug=true" "Turn on debug mode (a mistake)"
commit_file todo.txt "buy milk" "Tidy the to-do list"
run git revert --no-edit HEAD~1
run git log --oneline -4
assert_eq "$(cat config.txt)" "debug=false" "the bad change is undone"
assert_eq "$(git log -1 --format=%s)" "Revert \"Turn on debug mode (a mistake)\"" "by a NEW commit"
assert_eq "$(git log --format=%s | grep -c 'Turn on debug mode')" "2" "the original commit is still in history"

step "git reset --soft / --mixed / --hard, side by side"
for mode in soft mixed hard; do
  commit_file notes.txt "important" "Add notes ($mode test)"
  run git reset "--$mode" HEAD~1
  run git status --short
  case $mode in
    soft) assert_eq "$(git status --short)" "A  notes.txt" "--soft: the commit is gone, its changes are STAGED" ;;
    mixed) assert_eq "$(git status --short)" "?? notes.txt" "--mixed: the commit is gone, its changes are in the files, unstaged" ;;
    hard) assert_eq "$(git status --short)" "" "--hard: the commit AND its changes are gone" ;;
  esac
  rm -f notes.txt
done

step "The reflog remembers where HEAD has been"
lost=$(git rev-parse --short 'HEAD@{1}') # the commit just before the last reset --hard
run git reflog -6
run git reset --hard "$lost"
assert_eq "$(git log -1 --format=%s)" "Add notes (hard test)" "the 'lost' commit is back"
assert_eq "$(cat notes.txt)" "important" "with its content"

step "git clean: remove untracked files (always preview with -n first)"
touch build.tmp debug.log
run git clean -n
run git clean -f
assert_eq "$(git status --short)" "" "the untracked files are gone"

finish "lecture 4"
