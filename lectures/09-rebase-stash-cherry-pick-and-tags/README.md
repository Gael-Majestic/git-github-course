# Lecture 9 · Rebase, stash, cherry-pick and tags

## In this lecture you will learn

- **stash**: putting unfinished work aside for a moment;
- **rebase**: moving a branch onto a new starting point, and how it differs from merge;
- **interactive rebase**: cleaning up your own commits before sharing them;
- `--force-with-lease`: the safe way to update a branch you rebased;
- **cherry-pick**: copying one commit to another branch;
- **tags** and **releases**, with semantic version numbers.

## 1. Stash: a shelf for unfinished work

You are in the middle of a change when you need to switch branches to fix something urgent, but the work is not ready to
commit. **Stash** it: Git saves your uncommitted changes and gives you a clean working folder.

```text
 working folder with changes ── git stash ──► clean working folder      stash stack:  stash@{0}: WIP on main...
                                                                                       (newest on top)
 ... fix the urgent thing on another branch, come back ...

 clean working folder ── git stash pop ──► your changes are back, and removed from the stack
```

| Command | Does |
|---|---|
| `git stash` (or `git stash push -m "message"`) | save the changes, clean the folder |
| `git stash -u` | also stash untracked (new) files |
| `git stash list` | the saved stashes |
| `git stash pop` | re-apply the newest stash and remove it from the stack |
| `git stash apply` | re-apply it but keep it on the stack |
| `git stash drop` | delete a stash |

Stashes are meant to be short-lived: for anything you will come back to tomorrow, a commit on a branch is clearer.

## 2. Rebase: replaying commits on a new base

Your `feature` branch started from `main` at commit `B`. Since then `main` moved on (`C`). Lecture 5 integrated such
histories with a **merge**. A **rebase** does it differently: it takes your commits, and **replays them one by one on top of
the new `main`**, as if you had started your branch today.

```text
 before:                       D ── E ◄── feature
                              /
                     A ── B ── C ◄── main

 git switch feature
 git rebase main
                                    D' ── E' ◄── feature          D' and E' are NEW commits:
                                   /                              same changes, new parents, new ids
                     A ── B ── C ◄── main

 then git switch main && git merge feature   → a fast-forward: main simply moves to E'
                     A ── B ── C ── D' ── E' ◄── main, feature
```

| | merge | rebase |
|---|---|---|
| history | shows exactly what happened, with merge commits where branches joined | a straight line, as if work had happened one after the other |
| commits | the originals are kept | rewritten (new ids) |
| safe on shared branches? | yes | **no**: only rebase commits nobody else has |

A common team habit: **rebase your own feature branch onto `main`** before opening or updating a pull request, so it applies
cleanly on top of the latest code; use **merge** (or the PR's merge button) for integrating into `main`.

**Conflicts during a rebase** are resolved one commit at a time: fix the file, `git add` it, then `git rebase --continue`.
`git rebase --abort` returns to exactly where you started.

## 3. Interactive rebase: tidy up before you share

Before opening a pull request, your branch may contain commits like "wip", "fix typo", "really fix typo".
`git rebase -i HEAD~3` opens a list of the last three commits in your editor, where you choose what happens to each:

```text
pick 1a2b3c4 Add the contact form
pick 5d6e7f8 Fix typo in the form          → change "pick" to "fixup": melt into the previous commit
pick 9a0b1c2 Validate the e-mail field
```

| Word | Effect on that commit |
|---|---|
| `pick` | keep it as it is |
| `reword` | keep it, change the message |
| `squash` | combine with the previous commit, and edit the combined message |
| `fixup` | combine with the previous commit, keep the previous message |
| `edit` | stop there so you can amend it |
| `drop` | remove it |
| (reorder lines) | reorder the commits |

The same golden rule applies: only rewrite commits that have not been shared, or that only you work on.

## 4. Pushing a rebased branch: `--force-with-lease`

After rebasing a branch you had already pushed, its commits have new ids, so a normal `git push` is rejected (lecture 7).
You must overwrite the remote branch, but **safely**:

```bash
git push --force-with-lease
```

Unlike `--force`, `--force-with-lease` refuses if someone else pushed to that branch since you last fetched, so you cannot
silently destroy their commits. Use it only on **your own** branches, never on `main`.

## 5. Cherry-pick: copy one commit

`git cherry-pick <commit>` applies the change of **one** commit on top of your current branch, as a new commit. Typical use:
a bug was fixed on `main`, and the same fix is needed on the `release-1.x` branch, without bringing everything else from
`main`:

```text
 main:         A ── B ── F (fix) ── G
 release-1.x:  A ── R1
                        git switch release-1.x && git cherry-pick F
 release-1.x:  A ── R1 ── F'      (F' = the same change, a new commit)
```

## 6. Tags and releases

A **tag** is a permanent name for one commit, usually a version number:

```bash
git tag -a v1.0.0 -m "First stable release"    # an annotated tag: has its own message, author and date
git tag v1.0.1-rc1                             # a lightweight tag: just a name (fine for private markers)
git tag                                        # list tags
git show v1.0.0                                # the tag and the commit it points to
git push origin v1.0.0                         # tags are NOT pushed by default; push them explicitly
git push origin --tags                         # (or all of them)
git describe                                   # "v1.0.0-3-g5d6e7f8": 3 commits after v1.0.0
```

Version numbers usually follow **semantic versioning**, `MAJOR.MINOR.PATCH`:

- **PATCH** (1.0.0 → 1.0.1): bug fixes only;
- **MINOR** (1.0.1 → 1.1.0): new features, still compatible with existing users;
- **MAJOR** (1.1.0 → 2.0.0): changes that break compatibility.

On GitHub, a **release** is a tag plus release notes and downloadable files: `gh release create v1.0.0 --generate-notes`
writes the notes from the merged pull requests. Pushing a tag can also trigger an automated release workflow (see the
companion GitHub Actions course).

## The demo

[`demo.sh`](demo.sh) stashes and restores work in progress; rebases a feature branch onto an updated `main` (checking the new ids
and the straight history); resolves a conflict during a rebase; squashes commits with an interactive rebase driven by a script;
force-pushes a rebased branch with `--force-with-lease` (and shows it refusing when someone else pushed); cherry-picks a fix onto a
release branch; and creates annotated tags.

## Key takeaways

- `git stash` / `git stash pop`: set unfinished work aside briefly.
- Rebase replays your commits on a new base: straight history, new commit ids. Merge keeps history as it happened.
- Interactive rebase (`pick`, `reword`, `squash`, `fixup`, `drop`) tidies local commits before a pull request.
- Only rebase commits that are not shared; update a rebased branch of your own with `--force-with-lease`.
- `git cherry-pick` copies one commit to another branch.
- Annotated tags mark versions (`MAJOR.MINOR.PATCH`); push them explicitly; GitHub releases add notes and files.

## Exercises

1. Make a change, stash it, switch branches, come back, and pop the stash.
2. Create a feature branch with two commits; add a commit on `main`; rebase the branch onto `main` and compare `git log --oneline
   --graph` before and after.
3. Make three commits ("Add form", "fix typo", "fix typo again") and turn them into one with `git rebase -i HEAD~3` and `fixup`.
4. Create a `release-1.x` branch from an old commit, then cherry-pick a later fix from `main` onto it.
5. Tag a commit `v1.0.0` (annotated), make two more commits, and run `git describe`.

<details>
<summary>Solutions</summary>

```bash
echo "draft" >> notes.txt && git stash && git switch other && git switch - && git stash pop

git switch -c feature && git commit --allow-empty -m "Feature 1" && git commit --allow-empty -m "Feature 2"
git switch main && git commit --allow-empty -m "Main moved on"
git switch feature && git log --oneline --graph --all
git rebase main && git log --oneline --graph --all          # a straight line now

git rebase -i HEAD~3       # in the editor: keep "pick" on the first line, change the other two to "fixup"

git switch -c release-1.x HEAD~5 && git cherry-pick <id-of-the-fix-on-main>

git tag -a v1.0.0 -m "First release"
git commit --allow-empty -m "More" && git commit --allow-empty -m "Even more"
git describe                # v1.0.0-2-g<id>
```

</details>

## Official documentation

- [Pro Git, 7.3 Stashing and cleaning](https://git-scm.com/book/en/v2/Git-Tools-Stashing-and-Cleaning)
- [Pro Git, 3.6 Rebasing](https://git-scm.com/book/en/v2/Git-Branching-Rebasing) (including "The perils of rebasing")
- [Pro Git, 7.6 Rewriting history](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History)
- [Pro Git, 2.6 Tagging](https://git-scm.com/book/en/v2/Git-Basics-Tagging)
- [`git rebase`](https://git-scm.com/docs/git-rebase), [`git stash`](https://git-scm.com/docs/git-stash),
  [`git cherry-pick`](https://git-scm.com/docs/git-cherry-pick), [`git push --force-with-lease`](https://git-scm.com/docs/git-push#Documentation/git-push.txt---force-with-leaseltrefnamegt)
- [Semantic Versioning 2.0.0](https://semver.org/)
- [GitHub Docs: about releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases)

[Course index](../../README.md) · Previous: [Lecture 8](../08-collaborating-on-github/README.md) ·
Next: [Lecture 10 · Git internals and good practice](../10-internals-and-good-practice/README.md)
