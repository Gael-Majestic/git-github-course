#!/usr/bin/env bash
# Lecture 2 demo: the three areas and the life cycle of a file, checked with git status.
# shellcheck source=../../lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

short_status() { git status --short; } # one line per file: XY name (X = staged, Y = working folder)

step "A new file is untracked"
new_repo website
echo "<h1>Welcome</h1>" >index.html
run git status
assert_eq "$(short_status)" "?? index.html" "index.html is untracked (??)"

step "git add copies it into the staging area"
run git add index.html
run git status --short
assert_eq "$(short_status)" "A  index.html" "index.html is staged as a new file (A)"

step "git commit stores exactly what is staged"
tick
run git commit -m "'Add the home page'"
run git log --oneline
assert_eq "$(short_status)" "" "nothing left to commit: the working folder matches the last commit"
assert_eq "$(git log --format=%s)" "Add the home page" "one commit in the history"

step "Editing a committed file makes it modified (not staged)"
echo "<p>About us</p>" >>index.html
run git status --short
run git diff
assert_eq "$(short_status)" " M index.html" "modified in the working folder, not staged ( M)"

step "Staged AND modified: the staging area keeps the version you added"
run git add index.html
echo "<p>Contact</p>" >>index.html
run git status --short
assert_eq "$(short_status)" "MM index.html" "staged once, then modified again (MM)"
tick
run git commit -m "'Add the about section'"
run git show --stat --format=%s HEAD
assert_not_contains "$(git show HEAD:index.html)" "Contact" "the commit holds the STAGED version, without the later edit"
assert_eq "$(short_status)" " M index.html" "the later edit is still waiting in the working folder"
git add index.html
tick
git commit -q -m "Add the contact section"

step "Focused commits: stage only what belongs together"
echo "body { margin: 0 }" >style.css
echo "remember to buy a domain" >notes.txt
run git add style.css
tick
run git commit -m "'Add the stylesheet'"
assert_eq "$(short_status)" "?? notes.txt" "notes.txt was not part of that commit"

step ".gitignore keeps secrets and generated files out"
echo "API_KEY=do-not-commit" >.env
echo "debug output" >server.log
run git status --short
printf '.env\n*.log\nnotes.txt\n' >.gitignore
run cat .gitignore
run git status --short
assert_eq "$(short_status)" "?? .gitignore" "only .gitignore itself is left to commit"
assert_true "git confirms .env is ignored" git check-ignore -q .env
run git add .
tick
run git commit -m "'Ignore secrets, logs and notes'"
assert_not_contains "$(git ls-files)" ".env" "the secret file was never committed"

step "Deleting and renaming are changes too"
commit_file draft.html "<p>old draft</p>" "Add a draft page"
run git rm --quiet draft.html
run git mv style.css main.css
run git status --short
assert_contains "$(short_status)" "D  draft.html" "the deletion is staged (D)"
assert_contains "$(short_status)" "R  style.css -> main.css" "the rename is staged (R)"
assert_true "draft.html is gone from the working folder" test ! -e draft.html
tick
git commit -q -m "Remove the draft page and rename the stylesheet"

step "The history so far"
run git log --oneline
assert_eq "$(git rev-list --count HEAD)" "7" "seven focused commits"

finish "lecture 2"
