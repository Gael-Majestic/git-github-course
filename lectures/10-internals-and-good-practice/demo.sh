#!/usr/bin/env bash
# Lecture 10 demo: objects and hashes, refs as files, git bisect run, and secrets in history.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

step "An object's id is a hash of its content"
new_repo internals
run 'echo "hello" | git hash-object --stdin'
assert_eq "$(echo "hello" | git hash-object --stdin)" "ce013625030ba8dba906f756967f9e9ca394464a" "the same id as on every computer in the world"
run 'echo "hello!" | git hash-object --stdin'
if [[ "$(echo "hello!" | git hash-object --stdin)" != "$(echo "hello" | git hash-object --stdin)" ]]; then
  pass "one character more: a completely different id"
else
  fail "ids should differ"
fi

step "Identical files are stored once"
echo "same content" >a.txt
echo "same content" >b.txt
mkdir img
echo "fake image bytes" >img/logo.png
git add .
tick
git commit -q -m "Add files"
run git ls-tree -r HEAD
assert_eq "$(git rev-parse HEAD:a.txt)" "$(git rev-parse HEAD:b.txt)" "a.txt and b.txt are the SAME blob"

step "From a commit to its tree to its blobs (git cat-file)"
run git cat-file -t HEAD
run git cat-file -p HEAD
tree=$(git rev-parse 'HEAD^{tree}')
run git cat-file -p "$tree"
run git cat-file -p "$(git rev-parse HEAD:img/logo.png)"
assert_eq "$(git cat-file -t "$tree")" "tree" "a commit points to a tree"
assert_contains "$(git cat-file -p "$tree")" "img" "the tree lists names, including a sub-tree for the folder"
assert_eq "$(git cat-file -p HEAD:img/logo.png)" "fake image bytes" "a blob holds just the content"

step "Branches and HEAD are tiny text files"
run cat .git/HEAD
run git branch experiment
run "ls .git/refs/heads"
run cat .git/refs/heads/experiment
assert_eq "$(cat .git/refs/heads/experiment)" "$(git rev-parse HEAD)" "the branch file contains one commit id"

step "git bisect run: which of 16 commits broke the test?"
new_repo bisect-me
echo "status=ok" >health.txt
echo "version=0" >version.txt
git add .
tick
git commit -q -m "Version 0"
for n in $(seq 1 15); do
  echo "version=$n" >version.txt
  if [[ $n -eq 11 ]]; then echo "status=BROKEN" >health.txt; fi # the bug sneaks in with version 11
  git add .
  tick
  git commit -q -m "Version $n"
done
run git log --oneline -3
good=$(git rev-list --max-parents=0 HEAD)
run git bisect start HEAD "$good"
run "git bisect run sh -c 'grep -q status=ok health.txt'"
culprit=$(git log -1 --format=%s refs/bisect/bad)
steps=$(git bisect log | grep -c '^git bisect \(good\|bad\)' || true)
run git bisect reset
assert_eq "$culprit" "Version 11" "bisect names the first bad commit"
if ((steps <= 7)); then pass "in only $steps checks (binary search over 16 commits)"; else fail "too many steps: $steps"; fi

step "A deleted secret is still in the history"
new_repo leaky
echo "API_KEY=not-a-real-key-123" >config.env
git add config.env
tick
git commit -q -m "Add configuration"
git rm -q config.env
echo "config.env" >.gitignore
git add .gitignore
tick
git commit -q -m "Remove the secret and ignore config.env"
run ls -A
run git log --oneline -S not-a-real-key-123
run git show HEAD~1:config.env
assert_true "the file is gone from the working folder" test ! -e config.env
assert_eq "$(git show HEAD~1:config.env)" "API_KEY=not-a-real-key-123" "but anyone with the history can read it: rotate leaked keys!"

finish "lecture 10"
