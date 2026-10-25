#!/usr/bin/env bash
# Lecture 6 demo: a real merge conflict, read and resolved; aborting; taking one side.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

new_repo shop
printf '<h1>Welcome</h1>\n<p>Opening hours: 9 to 5</p>\n' >index.html
git add index.html
tick
git commit -q -m "Add the home page"

step "Two branches change the SAME line differently"
git switch -q -c feature
printf '<h1>Welcome to the best shop in town</h1>\n<p>Opening hours: 9 to 5</p>\n' >index.html
git commit -q -am "Make the welcome message enthusiastic"
git switch -q main
printf '<h1>Welcome to our shop</h1>\n<p>Opening hours: 9 to 5</p>\n' >index.html
tick
git commit -q -am "Name the shop in the welcome message"
run git log --oneline --graph --all

step "The merge stops with a conflict"
run_fails git merge feature
run git status --short
run git status
assert_eq "$(git status --short)" "UU index.html" "index.html is Unmerged, changed on both sides (UU)"

step "Git wrote both versions into the file, between markers"
run cat index.html
assert_contains "$(cat index.html)" "<<<<<<< HEAD" "the start marker: our version follows"
assert_contains "$(cat index.html)" ">>>>>>> feature" "the end marker: their version precedes it"
assert_contains "$(sed -n '2p' index.html)" "Welcome to our shop" "between <<<<<<< HEAD and =======: OUR line (main)"
assert_contains "$(sed -n '4p' index.html)" "best shop in town" "between ======= and >>>>>>>: THEIR line (feature)"
assert_eq "$(tail -1 index.html)" "<p>Opening hours: 9 to 5</p>" "the unchanged line merged fine, outside the markers"

step "Resolve: write the final text, remove the markers, add, commit"
printf '<h1>Welcome to our shop, the best in town</h1>\n<p>Opening hours: 9 to 5</p>\n' >index.html
run cat index.html
run git add index.html
run git status --short
tick
run git commit --no-edit
run git log --oneline --graph --all
assert_not_contains "$(cat index.html)" "<<<<<<<" "no markers left"
assert_eq "$(git show --no-patch --format=%P HEAD | wc -w | tr -d ' ')" "2" "the merge commit has two parents"

step "Changed your mind? git merge --abort puts everything back"
git switch -q -c colours
echo "body { color: red }" >style.css
git add style.css
tick
git commit -q -m "Red text"
git switch -q main
echo "body { color: blue }" >style.css
git add style.css
tick
git commit -q -m "Blue text"
run_fails git merge colours
run git status --short
run git merge --abort
run git status --short
assert_eq "$(git status --short)" "" "the working folder is clean again"
assert_eq "$(cat style.css)" "body { color: blue }" "main's version is untouched"

step "Take one side's whole file: --theirs (or --ours)"
run_fails git merge colours
run git checkout --theirs style.css
run git add style.css
tick
run git commit -m "\"Merge branch 'colours', keeping red\""
assert_eq "$(cat style.css)" "body { color: red }" "the file is exactly their version"

finish "lecture 6"
