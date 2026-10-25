#!/usr/bin/env bash
# Lecture 5 demo: branches as labels, switching, fast-forward and three-way merges, detached HEAD.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

new_repo site
commit_file index.html "<h1>Home</h1>" "Add the home page"
commit_file style.css "body { margin: 0 }" "Add styles"

step "A branch is just a label on a commit"
run git switch -c about-page
run git branch -v
assert_eq "$(git rev-parse about-page)" "$(git rev-parse main)" "the new branch points to the same commit as main"
assert_eq "$(cat .git/HEAD)" "ref: refs/heads/about-page" "HEAD now follows about-page"

step "Committing moves only the current branch"
commit_file about.html "<h1>About</h1>" "Add the about page"
commit_file about.html "<h1>About our team</h1>" "Describe the team"
run git log --oneline --all
assert_eq "$(git rev-list --count main)" "2" "main did not move (still 2 commits)"
assert_eq "$(git rev-list --count about-page)" "4" "about-page has 4 commits"

step "Switching branches changes the files in the folder"
run git switch main
run ls
assert_true "about.html is not in main" test ! -e about.html
run git switch about-page
run ls
assert_true "it is back on about-page" test -e about.html

step "Fast-forward merge: main has not moved, so its label just slides forward"
git switch -q main
run git merge about-page
assert_eq "$(git rev-parse main)" "$(git rev-parse about-page)" "main now points where about-page points"
assert_eq "$(git log --merges --oneline | wc -l | tr -d ' ')" "0" "no merge commit was needed"
run git branch -d about-page

step "Diverging work: a branch and main both get new commits"
run git switch -c footer
commit_file footer.html "<footer>(c) 2026</footer>" "Add a footer"
git switch -q main
commit_file style.css "body { margin: 0; font-family: sans-serif }" "Use a sans-serif font"
run git log --oneline --graph --all

step "Three-way merge: Git combines both and records a merge commit"
tick
run git merge footer -m "\"Merge branch 'footer'\""
run git log --oneline --graph --all
parents=$(git show --no-patch --format=%P HEAD | wc -w | tr -d ' ')
assert_eq "$parents" "2" "the merge commit has two parents"
assert_true "main now has the footer" test -e footer.html
assert_contains "$(cat style.css)" "sans-serif" "and keeps its own new font"
run git branch --merged
run git branch -d footer
assert_eq "$(git branch | wc -l | tr -d ' ')" "1" "only main is left; all the commits are still in history"

step "Detached HEAD: looking at an old commit"
first=$(git rev-list --max-parents=0 HEAD)
run git switch --detach "$first"
run git status
assert_eq "$(git branch --show-current)" "" "HEAD is not on any branch"
assert_true "the folder shows the old version (no about page)" test ! -e about.html
run git switch main
assert_eq "$(git branch --show-current)" "main" "back on main"

finish "lecture 5"
