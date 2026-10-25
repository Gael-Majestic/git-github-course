#!/usr/bin/env bash
# Lecture 3 demo: naming commits and exploring history with log, show, diff, blame and log -S.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

step "Build a small history (two authors, known times)"
new_repo shop
commit_file index.html "<h1>Welcome</h1>" "Add the home page"
printf '<h1>Welcome</h1>\n<p>About us</p>\n' >index.html
git add index.html
tick
git commit -q -m "Add the about section"
echo "price: R100" >prices.txt
git add prices.txt
tick
git -c user.name="Thandi Nkosi" -c user.email="thandi@example.com" commit -q -m "Add the price list"
printf '<h1>Welcome</h1>\n<p>About our team</p>\n<p>Contact</p>\n' >index.html
git add index.html
tick
git -c user.name="Thandi Nkosi" -c user.email="thandi@example.com" commit -q -m "Improve the about text and add contact"
echo "price: R120" >prices.txt
git add prices.txt
tick
git commit -q -m "Raise the price"
run git log --oneline
assert_eq "$(git rev-list --count HEAD)" "5" "five commits"

step "Naming commits: HEAD, HEAD~1, HEAD~2 ..."
run 'git log --oneline -1 HEAD'
run 'git log --oneline -1 HEAD~1'
run 'git log --oneline -1 HEAD~4'
assert_eq "$(git log -1 --format=%s HEAD~4)" "Add the home page" "HEAD~4 is the first commit"
assert_eq "$(git rev-parse HEAD~1)" "$(git rev-parse HEAD^)" "HEAD~1 and HEAD^ name the same commit (the parent)"

step "Filtering the log"
run git log --oneline --author=Thandi
run git log --oneline -- index.html
run git log --oneline --grep=price
run git log --stat -1
assert_eq "$(git log --format=%s --author=Thandi | wc -l | tr -d ' ')" "2" "Thandi made two of the commits"
assert_eq "$(git log --format=%s -- prices.txt | wc -l | tr -d ' ')" "2" "two commits touched prices.txt"

step "git show: one commit, or one file as it was"
run git show --stat --format="'%h %an: %s'" HEAD~1
run git show HEAD~2:prices.txt
assert_eq "$(git show HEAD~2:prices.txt)" "price: R100" "the old content of a file, straight from history"

step "git diff: comparing versions"
run git diff HEAD~3 HEAD~1 -- index.html
run git diff --stat HEAD~4 HEAD
echo "<footer>(c) 2026</footer>" >>index.html
echo "price: R150" >prices.txt
git add prices.txt
run git diff --stat
run git diff --staged --stat
run git diff HEAD --stat
assert_contains "$(git diff --name-only)" "index.html" "git diff: the unstaged change"
assert_eq "$(git diff --staged --name-only)" "prices.txt" "git diff --staged: the staged change only"
assert_eq "$(git diff HEAD --name-only | wc -l | tr -d ' ')" "2" "git diff HEAD: both"
git restore --staged prices.txt
git restore index.html prices.txt

step "Who changed this line, and when? (blame)"
run git blame --date=short index.html
assert_contains "$(git blame index.html | grep Contact)" "Thandi Nkosi" "the Contact line was last changed by Thandi"

step "When did 'R120' appear? (log -S searches the changes, not the messages)"
run git log --oneline -S R120
assert_eq "$(git log --format=%s -S R120)" "Raise the price" "log -S finds the commit that introduced the text"
run git grep -n Contact
assert_contains "$(git grep -n Contact)" "index.html:3" "git grep searches the tracked files"

finish "lecture 3"
