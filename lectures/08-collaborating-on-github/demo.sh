#!/usr/bin/env bash
# Lecture 8 demo: what GitHub does behind the buttons, offline.
# upstream.git = the original project, fork.git = the contributor's fork (both bare repositories).
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

as_owner() { git -c user.name="Owner" -c user.email="owner@example.com" "$@"; }
as_amara() { git -c user.name="Amara" -c user.email="amara@example.com" "$@"; }

step "The original project (upstream), created by its owner"
git init --bare -q "$SANDBOX/github/owner/project.git"
new_repo owner-work
echo "# Project" >README.md
git add README.md
tick
as_owner commit -q -m "Start the project"
git remote add origin "$SANDBOX/github/owner/project.git"
git push -q -u origin main
run git -C "$SANDBOX/github/owner/project.git" log --oneline

step "Amara forks it (a copy on 'GitHub' she can push to) and clones her fork"
run git clone -q --bare "$SANDBOX/github/owner/project.git" "$SANDBOX/github/amara/project.git"
cd "$SANDBOX" || exit 1
git clone -q "$SANDBOX/github/amara/project.git" amara-work
cd amara-work || exit 1
run git remote add upstream "$SANDBOX/github/owner/project.git"
run git remote -v
assert_eq "$(git remote | sort | tr '\n' ' ')" "origin upstream " "origin = her fork, upstream = the original"

step "She works on a branch and pushes it to HER fork"
git switch -q -c add-usage
printf '# Project\n\n## Usage\n' >README.md
tick
as_amara commit -q -am "Add a usage section"
printf '# Project\n\n## Usage\n\nRun: python main.py\n' >README.md
tick
as_amara commit -q -am "Fix the usage example (typo)"
run git push -u origin add-usage
assert_contains "$(git ls-remote --heads origin)" "add-usage" "the branch is on her fork"
assert_not_contains "$(git ls-remote --heads upstream)" "add-usage" "not on the original (she cannot push there)"

step "Pull request #1, merged with 'Create a merge commit'"
cd "$SANDBOX/owner-work" || exit 1
run git fetch -q "$SANDBOX/github/amara/project.git" add-usage
tick
run as_owner merge --no-ff -m "\"Merge pull request #1 from amara/add-usage\"" FETCH_HEAD
git push -q origin main
run git log --oneline --graph
assert_eq "$(git log --merges --format=%s)" "Merge pull request #1 from amara/add-usage" "a merge commit records the PR"
assert_eq "$(git rev-list --count main)" "4" "all of Amara's commits are kept (start + 2 + merge)"

step "Pull request #2, merged with 'Squash and merge'"
cd "$SANDBOX/amara-work" || exit 1
git switch -q main
git pull -q upstream main
git switch -q -c add-licence
echo "MIT Licence" >LICENSE
git add LICENSE
tick
as_amara commit -q -m "Add a licence"
echo "Copyright (c) 2026 Owner" >>LICENSE
tick
as_amara commit -q -am "Add the copyright line"
git push -q -u origin add-licence
cd "$SANDBOX/owner-work" || exit 1
git fetch -q "$SANDBOX/github/amara/project.git" add-licence
run as_owner merge --squash FETCH_HEAD
tick
run as_owner commit -q -m "\"Add the MIT licence (#2)\""
git push -q origin main
run git log --oneline --graph
assert_eq "$(git log -1 --format=%s)" "Add the MIT licence (#2)" "the two commits became ONE commit on main"
assert_eq "$(git log -1 --format=%P | wc -w | tr -d ' ')" "1" "a squash commit has a single parent: no merge commit"
assert_eq "$(git log --format=%s | grep -c 'copyright')" "0" "the branch's small 'fix' commits are not in main's history"

step "Amara syncs her fork with the original"
cd "$SANDBOX/amara-work" || exit 1
git switch -q main
run git fetch upstream
run git status --short --branch
run git merge --ff-only upstream/main
run git push origin main
assert_eq "$(git -C "$SANDBOX/github/amara/project.git" rev-parse main)" "$(git -C "$SANDBOX/github/owner/project.git" rev-parse main)" "her fork's main now matches the original"
run git branch -d add-usage
run git push origin --delete add-usage
assert_not_contains "$(git ls-remote --heads origin)" "add-usage" "merged branch deleted locally and on the fork"

finish "lecture 8"
