#!/usr/bin/env bash
# Lecture 9 demo: stash, rebase (and a rebase conflict), interactive rebase, --force-with-lease,
# cherry-pick and tags.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

new_repo app
commit_file app.py "print('v1')" "Start the app"
commit_file README.md "# App" "Add a README"

step "git stash: set unfinished work aside"
echo "print('half-written feature')" >>app.py
echo "scratch" >todo.txt
run git status --short
run git stash push -u -m "'half-written feature'"
run git stash list
assert_eq "$(git status --short)" "" "the working folder is clean (untracked file stashed too, -u)"
run git stash pop
assert_contains "$(cat app.py)" "half-written" "the changes are back"
assert_eq "$(git stash list | wc -l | tr -d ' ')" "0" "and the stash stack is empty again"
git restore app.py
rm todo.txt

step "Rebase: replay a feature branch on top of an updated main"
git switch -q -c feature
commit_file form.py "form = 'contact'" "Add the contact form"
commit_file form.py "form = 'contact'  # validated" "Validate the form"
old_ids=$(git rev-list --reverse main..feature | tr '\n' ' ')
git switch -q main
commit_file LICENSE "MIT" "Add a licence"
git switch -q feature
run git log --oneline --graph --all
run git rebase main
run git log --oneline --graph --all
new_ids=$(git rev-list --reverse main..feature | tr '\n' ' ')
assert_eq "$(git merge-base main feature)" "$(git rev-parse main)" "the branch now starts from the latest main"
assert_eq "$(git log --merges --oneline | wc -l | tr -d ' ')" "0" "a straight line: no merge commit"
if [[ "$old_ids" != "$new_ids" ]]; then pass "the replayed commits have NEW ids"; else fail "ids unchanged"; fi
git switch -q main
run git merge feature
assert_eq "$(git rev-parse main)" "$(git rev-parse feature)" "merging a rebased branch is a fast-forward"

step "A conflict during a rebase: fix, add, continue"
git switch -q -c greeting
commit_file app.py "print('hello, world')" "Greet the world"
git switch -q main
commit_file app.py "print('hello, Cape Town')" "Greet Cape Town"
git switch -q greeting
run_fails git rebase main
run git status --short
echo "print('hello, world and Cape Town')" >app.py
run git add app.py
run GIT_EDITOR=true git rebase --continue
assert_eq "$(cat app.py)" "print('hello, world and Cape Town')" "the resolved version is in the replayed commit"
assert_eq "$(git merge-base main greeting)" "$(git rev-parse main)" "and the branch sits on top of main"

step "Interactive rebase: squash 'fix typo' commits before sharing"
git switch -q main
git switch -q -c docs
commit_file guide.md "How to use the app" "Write the user guide"
commit_file guide.md "How to use the app." "Fix typo"
commit_file guide.md "How to use the app. Run app.py." "Fix typo again"
run git log --oneline -3
# Normally an editor opens with "pick" lines. Here sed edits that list: lines 2 and 3 become "fixup".
run "GIT_SEQUENCE_EDITOR=\"sed -i -e '2,3s/^pick/fixup/'\" git rebase -i HEAD~3"
run git log --oneline -1
assert_eq "$(git rev-list --count main..docs)" "1" "three commits became one"
assert_eq "$(git log -1 --format=%s)" "Write the user guide" "with the first commit's message (fixup)"
assert_eq "$(cat guide.md)" "How to use the app. Run app.py." "and the content of the last"

step "--force-with-lease: update a rebased branch on the remote, safely"
git init --bare -q "$SANDBOX/github/app.git"
git remote add origin "$SANDBOX/github/app.git"
git push -q origin main docs
git commit -q --amend -m "Write the user guide for app.py"
run_fails git push origin docs
assert_contains "$(cat "$SANDBOX/.out")" "rejected" "a normal push is refused: the branch's commit was rewritten"
run git push --force-with-lease origin docs
assert_eq "$(git -C "$SANDBOX/github/app.git" log -1 --format=%s docs)" "Write the user guide for app.py" "the remote branch was updated"
cd "$SANDBOX" || exit 1
git clone -q "$SANDBOX/github/app.git" colleague
cd colleague || exit 1
git switch -q docs
echo "Extra tip" >>guide.md
git -c user.name=Ben -c user.email=ben@example.com commit -q -am "Add a tip"
git push -q origin docs
cd "$SANDBOX/app" || exit 1
git commit -q --amend -m "Write the user guide (final)"
run_fails git push --force-with-lease origin docs
assert_contains "$(cat "$SANDBOX/.out")" "stale info" "with someone else's new commit on the branch, --force-with-lease refuses"

step "Cherry-pick: copy one fix to a release branch"
git switch -q main
git switch -q -c release-1.x "$(git log --format=%H --grep="Add a README")" # the 1.x line, before later work
git switch -q main
commit_file security.txt "patched" "Fix a security issue"
fix=$(git rev-parse HEAD)
git switch -q release-1.x
run git cherry-pick "$fix"
assert_eq "$(git log -1 --format=%s)" "Fix a security issue" "the fix is on the release branch"
if [[ "$(git rev-parse HEAD)" != "$fix" ]]; then pass "as a new commit (new id)"; else fail "same id"; fi
assert_true "without the other commits from main" test ! -e LICENSE

step "Tags: names for versions"
git switch -q main
run git tag -a v1.0.0 -m "'First stable release'"
commit_file CHANGELOG.md "1.0.1: small fixes" "Start a changelog"
run git tag
run git describe
run git show --no-patch --format=%s v1.0.0
assert_contains "$(git describe)" "v1.0.0-1-g" "describe: one commit after v1.0.0"
assert_eq "$(git cat-file -t v1.0.0)" "tag" "an annotated tag is its own object, with a message"

finish "lecture 9"
