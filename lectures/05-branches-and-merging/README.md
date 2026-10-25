# Lecture 5 · Branches and merging

## In this lecture you will learn

- what a **branch** really is (a movable label on a commit), and what **`HEAD`** is;
- how to create, switch between and delete branches;
- why branches make it safe to experiment and to work in parallel;
- the two kinds of **merge**: **fast-forward** and **three-way**;
- how to read `git log --graph`, and what "detached HEAD" means.

## 1. Why branches?

You are halfway through a new feature when a user reports an urgent bug in the version that is live. Without
branches you would have to finish (or throw away) the feature before fixing the bug. With branches:

- `main` holds the stable version;
- each new piece of work (a feature, a fix, an experiment) gets **its own branch**, where you commit freely
  without disturbing `main`;
- when the work is ready, it is **merged** into `main`; an experiment that fails is simply deleted.

Every team workflow on GitHub (lecture 8) is built on this idea.

## 2. A branch is a label on a commit

A branch is **not** a copy of your files. It is just a **name that points to a commit**, like a sticky note. When you
commit on a branch, the note **moves forward** to the new commit. `HEAD` is a special pointer that says **which
branch you are on**.

```text
                                ┌──────┐
                                │ main │ ◄── HEAD
                                └──┬───┘
                                   ▼
   A ◄──── B ◄──── C
```

`git branch feature` (or `git switch -c feature`, which also switches to it) creates a **new label on the same commit**:

```text
                                ┌──────┐
                                │ main │
                                └──┬───┘
   A ◄──── B ◄──── C ◄─────────────┘
                   ▲
                ┌──┴──────┐
       HEAD ──► │ feature │          (git switch -c feature: a new label, and HEAD now follows it)
                └─────────┘
```

Now commit twice on `feature`: only the label `HEAD` points to moves. `main` stays where it was:

```text
                   ┌──────┐
                   │ main │
                   └──┬───┘
   A ◄──── B ◄──── C ◄──── D ◄──── E
                                   ▲
                                ┌──┴──────┐
                       HEAD ──► │ feature │
                                └─────────┘
```

Creating a branch costs almost nothing (a tiny file holding a commit id), which is why Git users create branches
for everything.

## 3. Switching branches

`git switch main` moves `HEAD` to `main` **and changes the files in your folder** to match that commit: files
added on `feature` disappear from the folder, edited files go back to `main`'s version. Switch back and they
return. Nothing is lost: it is all in the commits.

Git refuses to switch if you have uncommitted changes that the switch would overwrite. Commit them first (or
stash them, lecture 9).

| Command | Does |
|---|---|
| `git branch` | list branches; `*` marks the current one |
| `git branch -v` | ... with the last commit of each |
| `git switch name` | go to an existing branch |
| `git switch -c name` | create a branch here and go to it |
| `git branch -d name` | delete a branch that has been merged |
| `git branch -D name` | delete a branch even if not merged (its commits stay in the reflog for a while) |

(Older tutorials use `git checkout name` and `git checkout -b name`; `git switch` does the same with a clearer name.)

## 4. Merging

To bring the work from `feature` into `main`, switch to the branch that should **receive** the changes and merge
the other into it:

```bash
git switch main
git merge feature
```

### Fast-forward merge

If `main` has not moved since `feature` was created, there is nothing to combine: Git simply **slides the `main`
label forward** to where `feature` is. No new commit is made.

```text
 before:  A ── B ── C ◄── main                 after:  A ── B ── C ── D ── E ◄── main
                     \                                                   ◄── feature
                      D ── E ◄── feature
```

### Three-way merge

If **both** branches have new commits (someone fixed a bug on `main` while you worked on `feature`), the histories
have **diverged**. Git then compares three versions, the two branch tips and their **common ancestor** (`C`), combines
the changes, and records the result in a new **merge commit** that has **two parents**:

```text
 before:                                        after git merge feature (on main):
           D ── E ◄── feature                              D ── E ◄── feature
          /                                               /      \
 A ── B ── C ── F ◄── main                       A ── B ── C ── F ── M ◄── main
                                                          M = merge commit, parents F and E
```

If the two branches changed **different** parts of the files, Git combines them automatically. If they changed
**the same lines** differently, Git cannot guess which is right: that is a **merge conflict**, the topic of lecture 6.

### Reading the graph

`git log --oneline --graph --all` draws the history as text:

```text
*   7c1d2a0 (HEAD -> main) Merge branch 'feature'
|\
| * 3e4f5a6 (feature) Add the contact form
| * 2d3e4f5 Add the contact page
* | 1a2b3c4 Fix a typo on the home page
|/
* 0f1e2d3 Add the home page
```

After merging, delete the branch label with `git branch -d feature`: the commits stay in the history; only the label
goes.

## 5. Detached HEAD

`git switch --detach <commit>` (or `git checkout <commit-id>`) puts `HEAD` directly on a commit instead of on a branch.
This is useful to look at an old version, but new commits you make there belong to **no branch**, and become hard to find
once you switch away. Git warns you with "You are in 'detached HEAD' state". If you want to keep work started there,
create a branch: `git switch -c new-branch`.

## The demo

[`demo.sh`](demo.sh) creates a feature branch and shows that `main` does not move; switches and watches files appear and
disappear; performs a fast-forward merge and then a three-way merge (checking that the merge commit has two parents); draws
the graph; deletes merged branches; and visits an old commit in detached HEAD state.

## Key takeaways

- A branch is a movable label on a commit; `HEAD` says which branch you are on; committing moves only that label.
- `git switch -c name` creates and switches; switching changes the files in your folder.
- Merge into the branch you are on: `git switch main && git merge feature`.
- Fast-forward: the label slides forward. Three-way: a merge commit with two parents.
- `git log --oneline --graph --all` shows branches and merges. Delete merged branches with `git branch -d`.

## Exercises

1. In a practice repository, create a branch `about-page`, make two commits on it, and check that `main` did not move
   (`git log --oneline main`).
2. Switch between `main` and `about-page` and watch the files in your folder change.
3. Merge `about-page` into `main`. Was it a fast-forward? How can you tell?
4. Create a branch `footer`, commit on it, then switch to `main` and commit a change to a **different** file. Merge
   `footer` into `main` and look at the graph.
5. Find the commit with two parents: `git log --merges`, then `git show --format=%P <id>`.

<details>
<summary>Solutions</summary>

```bash
git switch -c about-page
echo "About" > about.html && git add about.html && git commit -m "Add the about page"
echo "Team" >> about.html && git commit -am "Describe the team"
git log --oneline main                 # main still ends before the two commits

git switch main && ls                  # about.html is not here
git switch about-page && ls            # it is back

git switch main && git merge about-page   # "Fast-forward": main simply moved; no merge commit

git switch -c footer && echo "(c) 2026" > footer.html && git add . && git commit -m "Add a footer"
git switch main && echo "body{}" > style.css && git add . && git commit -m "Add styles"
git merge footer -m "Merge branch 'footer'"
git log --oneline --graph --all
git log --merges --oneline
git show --no-patch --format=%P HEAD   # two parent ids
```

</details>

## Official documentation

- [Pro Git, 3.1 Branches in a nutshell](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell)
- [Pro Git, 3.2 Basic branching and merging](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging)
- [`git switch`](https://git-scm.com/docs/git-switch), [`git branch`](https://git-scm.com/docs/git-branch),
  [`git merge`](https://git-scm.com/docs/git-merge)

[Course index](../../README.md) · Previous: [Lecture 4](../04-undoing-things/README.md) ·
Next: [Lecture 6 · Merge conflicts](../06-merge-conflicts/README.md)
