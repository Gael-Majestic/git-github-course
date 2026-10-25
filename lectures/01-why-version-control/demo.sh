#!/usr/bin/env bash
# Lecture 1 demo: configuring Git, configuration levels, and what a repository is.
# Everything happens in a temporary sandbox; your own Git settings are never touched.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

step "Which Git is installed?"
run git --version
assert_contains "$(git --version)" "git version" "Git is installed"

step "Global settings (in this sandbox's home folder, not yours)"
run git config --global user.name
run git config --global user.email
run git config --global init.defaultBranch
assert_eq "$(git config --global user.name)" "Demo Student" "the global user.name is set"

step "A repository is a folder with a .git directory inside"
new_repo website
run ls -A
run 'ls .git | sort'
assert_true "git init created the .git folder" test -d .git
assert_true ".git contains the object database" test -d .git/objects
assert_eq "$(git branch --show-current)" "main" "the first branch is called main (init.defaultBranch)"

step "A local setting overrides the global one, in this repository only"
run git config user.email "student@university.ac.za"
run git config user.email
assert_eq "$(git config user.email)" "student@university.ac.za" "inside the repository: the local value wins"
cd "$SANDBOX" || exit 1
run git config user.email
assert_eq "$(git config user.email)" "student@example.com" "outside it: the global value"
cd "$SANDBOX/website" || exit 1

step "Where does each setting come from?"
run "git config --list --show-origin | grep -E 'user\.(name|email)'"
assert_contains "$(git config --list --show-origin)" ".git/config" "the local setting is stored in .git/config"

step "Delete .git and the folder is no longer a repository"
rm -rf .git
assert_fails "git status fails outside a repository" git status
note "(all the history lives in .git: never delete it unless you mean to)"

finish "lecture 1"
