#!/usr/bin/env bash
# Lecture 7 demo: remotes offline. A bare repository in the sandbox plays the part of GitHub;
# Thandi and Ben each have their own clone.
# shellcheck source=lib/demo.sh
source "$(dirname "$0")/../../lib/demo.sh"

as_thandi() { git -c user.name="Thandi" -c user.email="thandi@example.com" "$@"; }
as_ben() { git -c user.name="Ben" -c user.email="ben@example.com" "$@"; }

step "'GitHub': an empty bare repository (a repository without a working folder, like a server's)"
run git init --bare -q "$SANDBOX/github/shop.git"
assert_true "the bare repository has no working folder, only Git's data" test -f "$SANDBOX/github/shop.git/HEAD"

step "Thandi publishes her existing project"
new_repo thandi-shop
echo "<h1>Shop</h1>" >index.html
git add index.html
tick
as_thandi commit -q -m "Add the home page"
run git remote add origin "$SANDBOX/github/shop.git"
run git remote -v
run git push -u origin main
run git branch -vv
assert_eq "$(git rev-parse main)" "$(git -C "$SANDBOX/github/shop.git" rev-parse main)" "GitHub's main is now Thandi's main"
assert_eq "$(git rev-parse --abbrev-ref '@{upstream}')" "origin/main" "main tracks origin/main (-u)"

step "Ben clones it: all the history, with origin already set up"
cd "$SANDBOX" || exit 1
run git clone -q "$SANDBOX/github/shop.git" ben-shop
cd ben-shop || exit 1
run git log --oneline
assert_eq "$(git log -1 --format=%s)" "Add the home page" "the clone has the history"

step "Ben commits and pushes"
echo "body { margin: 0 }" >style.css
git add style.css
tick
as_ben commit -q -m "Add styles"
run git status --short --branch
run git push
assert_contains "$(git status)" "up to date with 'origin/main'" "Ben is in sync after pushing"

step "fetch only downloads; Thandi's files do not change"
cd "$SANDBOX/thandi-shop" || exit 1
run git fetch
run git status --short --branch
assert_contains "$(git status)" "behind 'origin/main' by 1 commit" "Thandi is behind by Ben's commit"
assert_true "but her folder does not have style.css yet" test ! -e style.css

step "pull = fetch + merge"
run git pull
assert_true "now she has Ben's file" test -e style.css

step "Both commit at the same time: the second push is rejected"
cd "$SANDBOX/ben-shop" || exit 1
git pull -q
echo "<p>Open 9 to 5</p>" >hours.html
git add hours.html
tick
as_ben commit -q -m "Add opening hours"
git push -q
cd "$SANDBOX/thandi-shop" || exit 1
echo "<p>Call us: 021 555 0100</p>" >contact.html
git add contact.html
tick
as_thandi commit -q -m "Add contact details"
run_fails git push
assert_contains "$(cat "$SANDBOX/.out")" "rejected" "Git refuses: the push would throw away Ben's commit"

step "Integrate first, then push"
tick
run git -c user.name=Thandi -c user.email=thandi@example.com pull --no-rebase --no-edit
run git push
run git log --oneline --graph
assert_true "Thandi has Ben's file" test -e hours.html
assert_eq "$(git -C "$SANDBOX/github/shop.git" log -1 --format=%P main | wc -w | tr -d ' ')" "2" "GitHub's main ends with a merge commit that joins both"

step "Publishing a branch"
git switch -q -c gallery
echo "<img src=shop.jpg>" >gallery.html
git add gallery.html
tick
as_thandi commit -q -m "Add a photo gallery"
run git push -u origin gallery
run "git ls-remote --heads origin | sed 's/^[0-9a-f]* *//'"
assert_contains "$(git ls-remote --heads origin)" "refs/heads/gallery" "the branch now exists on 'GitHub'"
cd "$SANDBOX/ben-shop" || exit 1
git fetch -q
run git switch gallery
assert_eq "$(git rev-parse --abbrev-ref '@{upstream}')" "origin/gallery" "Ben's new local branch tracks origin/gallery"

finish "lecture 7"
