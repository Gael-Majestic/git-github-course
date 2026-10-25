# Lecture 4 · Undoing things

## In this lecture you will learn

- how to undo changes at each stage: in the working folder, in the staging area, and in commits;
- how to fix the last commit with `--amend`;
- the difference between **`git revert`** (safe, adds a commit) and **`git reset`** (moves history back);
- what `reset --soft`, `--mixed` and `--hard` each do, with a picture;
- the **reflog**, Git's safety net, and the one golden rule about rewriting history.

## 1. Find your situation

Most "undo" questions fall into one of these rows. Read it from the left: what do you want to undo?

| I want to... | Command | Safe? |
|---|---|---|
| throw away my edits to a file (not staged) | `git restore file` | edits are **lost** |
| unstage a file (keep my edits) | `git restore --staged file` | yes |
| change the message of the last commit, or add a forgotten file to it | `git commit --amend` | yes, **if not pushed yet** |
| undo a commit that others already have (pushed) | `git revert <commit>` | yes: adds a new commit |
| take the last commit(s) back, keeping the changes | `git reset --soft HEAD~1` | yes, if not pushed |
| take the last commit(s) back and throw the changes away | `git reset --hard HEAD~1` | changes **lost** (but see the reflog) |
| delete untracked files (build output, junk) | `git clean -n` (preview), then `git clean -f` | files **lost** |
| get back something I lost with reset or a deleted branch | `git reflog`, then reset or branch to the old id | yes |

Older tutorials use `git checkout -- file` and `git reset HEAD file` for the first two rows; `git restore` (Git 2.23+)
does the same with clearer names.

## 2. Undoing in the working folder and the staging area

```text
 WORKING FOLDER   ◄── git restore file ──────────  STAGING AREA (or last commit)
 (your edits)         "make the file like the       the file goes back to the staged version;
                       staged version again"        your unstaged edits are GONE

 STAGING AREA     ◄── git restore --staged file ── LAST COMMIT
                      "unstage: make the staged     your edits stay in the working folder
                       version like the commit"
```

`git restore` on unstaged edits is one of the few ways to really lose work in Git: those edits were never
stored anywhere. Pause before you run it.

## 3. Fixing the last commit: `--amend`

Typo in the message? Forgot to add a file? Before you push, `git commit --amend` **replaces** the last commit with a
new one:

```bash
git commit --amend -m "Add the contact page"      # new message
git add forgotten.css
git commit --amend --no-edit                       # same message, now including the file
```

The result is a **new** commit with a **new id**; the old one disappears from the branch. That is fine for
commits only you have. Never amend a commit you have already pushed and others may have pulled (see the golden
rule).

## 4. `git revert`: undo by adding a commit

`git revert <commit>` creates a **new** commit that does the **opposite** of an old one. History is not changed;
it only grows:

```text
 before:   A ── B ── C (bad) ── D                           ◄── main

 git revert C:
           A ── B ── C (bad) ── D ── C' "Revert 'C'"        ◄── main
                                     (removes exactly what C added)
```

Because nothing is rewritten, `revert` is the **safe** way to undo commits that are already on GitHub: everyone
just pulls one more commit. It can undo any commit, not only the last.

## 5. `git reset`: move the branch back

`git reset <commit>` moves your branch (and `HEAD`) back to an older commit, as if the later commits had never
happened on this branch. The three modes differ in **what happens to the changes from the commits you took back**:

```text
                         HEAD / branch     staging area        working folder
                         moved back?       reset to commit?    reset to commit?
 git reset --soft  X        yes               no                  no          → changes are STAGED, ready to re-commit
 git reset --mixed X        yes               yes                 no          → changes are in your files, unstaged
 (the default)
 git reset --hard  X        yes               yes                 yes         → changes are GONE from all three areas
```

```text
 before:          A ── B ── C ◄── main          (C has the change you want to undo)

 reset --soft B:  A ── B ◄── main      C's changes: staged       (re-commit them, e.g. with a better message)
 reset --mixed B: A ── B ◄── main      C's changes: in your files, unstaged
 reset --hard B:  A ── B ◄── main      C's changes: gone (C still exists in the reflog for a while)
```

Typical uses: `git reset --soft HEAD~3` to squash your last three local commits into one; `git reset --hard
origin/main` to throw away local experiments and match the server exactly.

## 6. The safety net: `git reflog`

Git keeps a journal of where `HEAD` has been: every commit, checkout, reset, merge and amend. Commits you "lost" with
`reset --hard` or `--amend`, or on a deleted branch, are still in the repository and listed in the reflog for
(by default) at least 30 days:

```console
$ git reflog
d1e2f3a HEAD@{0}: reset: moving to HEAD~1
9b8c7d6 HEAD@{1}: commit: Add the contact page       ← the commit we "lost"
...
$ git reset --hard 9b8c7d6        # back to where we were
```

So in Git, **committed work is very hard to lose**. Uncommitted work is not protected: commit often.

## 7. The golden rule

> **Do not rewrite history that others have.**

`--amend`, `reset` (and `rebase`, lecture 9) replace commits with new ones. On your own machine, before pushing,
that is fine and useful. Once a commit is pushed and someone else may have it, rewriting it forces everyone to
untangle two versions of history. For shared commits, use **`git revert`**.

## The demo

[`demo.sh`](demo.sh) acts out every row of the table in section 1: restoring and unstaging, amending, reverting a
bad commit, the three kinds of reset side by side, cleaning untracked files, and recovering "lost" commits from the
reflog, with checks after each step.

## Key takeaways

- Working folder: `git restore file` (discards edits). Staging area: `git restore --staged file` (keeps edits).
- Last commit, not pushed: `git commit --amend`.
- Shared commits: `git revert` adds an opposite commit; history is untouched.
- `git reset` moves the branch back: `--soft` keeps changes staged, `--mixed` unstaged, `--hard` discards them.
- `git reflog` finds commits you thought were lost. Uncommitted work has no safety net.
- Never rewrite history that others have.

## Exercises

1. Edit a tracked file, then throw the edit away. Edit it again, stage it, then unstage it while keeping the edit.
2. Commit with a typo in the message and fix it with `--amend`. Compare the commit id before and after.
3. Make a "bad" commit, then a good one on top. Undo only the bad one without rewriting history.
4. Make three small commits, then turn them into one commit with `git reset --soft HEAD~3` and a single commit.
5. Run `git reset --hard HEAD~1`, then get the commit back using `git reflog`.

<details>
<summary>Solutions</summary>

```bash
echo "oops" >> README.md && git restore README.md
echo "keep me" >> README.md && git add README.md && git restore --staged README.md

git commit -m "Ad the page"; git log --oneline -1          # note the id
git commit --amend -m "Add the page"; git log --oneline -1 # a different id

git revert <id-of-bad-commit>        # creates "Revert '...'"; the good commit stays

git reset --soft HEAD~3 && git commit -m "One clear commit instead of three"

git reset --hard HEAD~1
git reflog                           # find the line just before "reset: moving to HEAD~1"
git reset --hard HEAD@{1}            # or the id shown on that line
```

</details>

## Official documentation

- [Pro Git, 2.4 Undoing things](https://git-scm.com/book/en/v2/Git-Basics-Undoing-Things)
- [Pro Git, 7.7 Reset demystified](https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified)
- [`git restore`](https://git-scm.com/docs/git-restore), [`git revert`](https://git-scm.com/docs/git-revert),
  [`git reset`](https://git-scm.com/docs/git-reset), [`git reflog`](https://git-scm.com/docs/git-reflog),
  [`git clean`](https://git-scm.com/docs/git-clean)

[Course index](../../README.md) · Previous: [Lecture 3](../03-exploring-history/README.md) ·
Next: [Lecture 5 · Branches and merging](../05-branches-and-merging/README.md)
