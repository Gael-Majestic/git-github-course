# Lecture 6 · Merge conflicts

## In this lecture you will learn

- why merge conflicts happen, and why they are normal and nothing to fear;
- how to read the **conflict markers** Git puts in a file;
- the steps to **resolve** a conflict, and how to **abort** a merge;
- shortcuts for taking one side completely (`--ours`, `--theirs`);
- habits that make conflicts rare and small.

## 1. Why conflicts happen

When you merge two branches, Git combines their changes automatically **as long as they touched different parts** of
the files: different files, or different lines of the same file. A **conflict** happens when both branches changed
**the same lines** in different ways (or one deleted a file the other changed). Git cannot know which version is
right, so it stops and asks you.

```text
                         index.html line 1:
           ┌─ main:      <h1>Welcome to our shop</h1>
 common ───┤
 ancestor  └─ feature:   <h1>Welcome to the best shop in town</h1>
 <h1>Welcome</h1>
                         two different changes to the SAME line → Git cannot choose → conflict
```

A conflict is not an error and nothing is broken: it is Git saying "two people made different decisions here; you
decide".

## 2. What Git does

```console
$ git merge feature
Auto-merging index.html
CONFLICT (content): Merge conflict in index.html
Automatic merge failed; fix conflicts and then commit the result.
```

The merge is now **paused**. `git status` lists the conflicted files under "Unmerged paths" (`both modified:`), and
Git has written **both versions** into each conflicted file, between markers:

```text
<<<<<<< HEAD                                  ← start: the version on YOUR current branch (main)
<h1>Welcome to our shop</h1>
=======                                       ← divider
<h1>Welcome to the best shop in town</h1>
>>>>>>> feature                               ← end: the version from the branch being merged
<p>Opening hours: 9 to 5</p>                  ← lines outside the markers merged fine
```

- Between `<<<<<<< HEAD` and `=======`: what **your** branch has ("ours").
- Between `=======` and `>>>>>>> feature`: what the **other** branch has ("theirs").
- Everything outside the markers was merged automatically.

## 3. Resolving a conflict

1. **Open each conflicted file** and find the markers (search for `<<<<<<<`).
2. **Decide** what the final text should be: keep ours, keep theirs, or (often) combine both. Talk to the author of
   the other change if you are not sure what they intended.
3. **Delete the three marker lines** and leave exactly the text you want:

   ```text
   <h1>Welcome to the best shop in town</h1>
   <p>Opening hours: 9 to 5</p>
   ```

4. **Mark it resolved** by staging it: `git add index.html`.
5. When every conflict is resolved, **finish the merge**: `git commit` (Git proposes a message such as
   "Merge branch 'feature'").

Then run the tests or open the page: a merge can be free of conflict markers and still be wrong if the two changes
do not fit together.

```mermaid
flowchart LR
    M["git merge feature"] --> C{"conflict?"}
    C -- no --> D["merge commit made"]
    C -- yes --> E["edit files:<br/>choose, combine,<br/>remove markers"]
    E --> A["git add file"]
    A --> F["git commit"]
    C -- "changed my mind" --> X["git merge --abort<br/>(back to before the merge)"]
```

## 4. Useful commands during a conflict

| Command | Does |
|---|---|
| `git status` | which files are still conflicted |
| `git diff` | the conflicting parts |
| `git merge --abort` | cancel the merge; everything goes back to how it was before you ran `git merge` |
| `git checkout --ours file` | take **your** branch's whole version of the file |
| `git checkout --theirs file` | take the **other** branch's whole version |
| `git log --merge --oneline` | the commits on both sides that touched the conflicting files |

Editors make this easier: **VS Code** highlights conflicts with buttons "Accept Current", "Accept Incoming", "Accept
Both", and has a three-pane merge editor; `git mergetool` opens a configured tool.

## 5. Making conflicts rare and small

- **Merge often**: bring `main` into your branch regularly (`git merge main`, or rebase, lecture 9), so differences stay
  small.
- **Keep branches short-lived and focused**: a branch that lives for a day conflicts far less than one that lives for a
  month.
- **Communicate**: if two people must change the same file, agree who does what.
- **Format code automatically** (a formatter such as Prettier, Black or Ruff for the whole team), so nobody's commit
  "changes" a thousand lines of spacing.
- **Do not mix big reformatting with real changes** in one commit.

## The demo

[`demo.sh`](demo.sh) creates two branches that change the same line, runs the merge and shows the conflict (in `git
status` and in the file), resolves it by combining both versions, and checks the result. It then shows `git merge
--abort` and resolving a whole file with `--theirs`.

## Key takeaways

- A conflict means both branches changed the same lines; Git stops and lets you decide.
- Markers: `<<<<<<< HEAD` (yours) `=======` (divider) `>>>>>>> branch` (theirs).
- Resolve: edit to the final text, remove the markers, `git add`, then `git commit`.
- `git merge --abort` undoes the whole merge attempt; `--ours` / `--theirs` take one side's whole file.
- Merge often, keep branches short, communicate, auto-format: conflicts stay rare and small.

## Exercises

1. Create a conflict on purpose: on two branches, change the same line of the same file differently, then merge.
2. Read `git status` and the conflict markers. Which part is "ours"?
3. Resolve the conflict by combining both versions, then finish the merge.
4. Create another conflict and back out of it with `git merge --abort`. Check that `git status` is clean.
5. Create a conflict and resolve it by taking the other branch's entire file.

<details>
<summary>Solutions</summary>

```bash
echo "Hello" > greeting.txt && git add . && git commit -m "Add a greeting"
git switch -c formal && echo "Good morning" > greeting.txt && git commit -am "Formal greeting"
git switch main && echo "Hi there" > greeting.txt && git commit -am "Casual greeting"
git merge formal                 # CONFLICT
git status                       # both modified: greeting.txt
cat greeting.txt                 # the part after <<<<<<< HEAD is ours (main's "Hi there")
printf 'Hi there, good morning\n' > greeting.txt   # combined, no markers
git add greeting.txt && git commit -m "Merge branch 'formal'"

# another conflict, then:
git merge --abort && git status  # clean again

# take theirs:
git checkout --theirs greeting.txt && git add greeting.txt && git commit -m "Merge, keeping the formal greeting"
```

</details>

## Official documentation

- [Pro Git, 3.2 Basic merge conflicts](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging#_basic_merge_conflicts)
- [Pro Git, 7.8 Advanced merging](https://git-scm.com/book/en/v2/Git-Tools-Advanced-Merging)
- [`git merge`: how conflicts are presented](https://git-scm.com/docs/git-merge#_how_conflicts_are_presented)
- [GitHub Docs: resolving a merge conflict on GitHub](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/addressing-merge-conflicts/resolving-a-merge-conflict-on-github)
- [VS Code: merge conflicts](https://code.visualstudio.com/docs/sourcecontrol/overview#_merge-conflicts)

[Course index](../../README.md) · Previous: [Lecture 5](../05-branches-and-merging/README.md) ·
Next: [Lecture 7 · Remotes and GitHub](../07-remotes-and-github/README.md)
