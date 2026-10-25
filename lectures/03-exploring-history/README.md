# Lecture 3 · Exploring history: log, show, diff, blame

## In this lecture you will learn

- how commits form a **chain**, and how to name any commit: ids, `HEAD`, `HEAD~2`;
- `git log` and its most useful options;
- `git show` to look at one commit, and `git diff` to compare any two versions;
- how to **search** history: who changed a line (`git blame`), and when a piece of text appeared
  (`git log -S`).

## 1. Commits form a chain

Every commit has a unique id: a 40-character **hash** such as `9fceb02d0ae598e95dc970b74767f19372d61af8`
(lecture 10 explains where it comes from). You usually only need the first 7 characters: `9fceb02`. Each
commit also stores the id of its **parent**, the commit before it, so the history is a chain:

```text
   1cb4593 ◄── eea4dd7 ◄── 9deaf6b ◄── d3cd9cf ◄── 98213b2   ◄── main ◄── HEAD
   "Add the     "Add the      "Add the     "Add the      "Rename the
    home page"   about..."     contact"     stylesheet"   stylesheet"
                                                          HEAD~0 = HEAD
                                             HEAD~1 ─────────┘
                                HEAD~2 ──────┘
```

- **`HEAD`** means "the commit you are on now" (usually the latest commit of your current branch).
- **`HEAD~1`** is its parent, **`HEAD~2`** the grandparent, and so on (`HEAD~` alone means `HEAD~1`).
- A **branch name** (`main`) also names the latest commit of that branch (lecture 5).

You can use any of these anywhere Git expects a commit: `git show HEAD~2`, `git diff 1cb4593 main`.

## 2. `git log`

```bash
git log                                # full details: id, author, date, message
git log --oneline                      # one line per commit: short id + summary
git log --oneline --graph --all        # draw branches and merges (lecture 5)
git log --stat                         # which files each commit changed, and how much
git log -p                             # the full changes (patches) of each commit
git log -3                             # only the last 3 commits
git log --author="Thandi"              # commits by an author
git log --since="2 weeks ago"          # by date
git log -- index.html                  # only commits that touched this file
git log --grep="contact"               # commits whose MESSAGE mentions "contact"
git log -S "price"                     # commits whose CHANGES added or removed "price"
```

Options combine: `git log --oneline --author=Thandi -- src/` is "Thandi's commits that touched `src/`, one per line".
Press `q` to leave the pager when the output is long.

## 3. `git show`: one commit in detail

```bash
git show HEAD          # the latest commit: message, author, date, and the changes it made
git show HEAD~2 --stat # just the list of changed files
git show HEAD:index.html   # the CONTENT of index.html as it was in that commit
```

## 4. `git diff`: comparing versions

`git diff` answers "what is different between A and B?", line by line:

```text
diff --git a/index.html b/index.html
@@ -1,2 +1,3 @@                      ← lines 1-2 of the old file, lines 1-3 of the new
 <h1>Welcome</h1>                    ← unchanged (context)
-<p>About us</p>                     ← removed line
+<p>About our team</p>               ← added line
+<p>Contact</p>
```

| Command | Compares |
|---|---|
| `git diff` | working folder ↔ staging area (changes not staged yet) |
| `git diff --staged` | staging area ↔ last commit (what will be committed) |
| `git diff HEAD` | working folder ↔ last commit (everything you changed) |
| `git diff HEAD~2 HEAD` | two commits |
| `git diff main feature` | two branches (lecture 5) |
| `git diff HEAD~3 -- style.css` | one file, then and now |
| `git diff --stat ...` | a summary: files and numbers of lines changed |

## 5. Searching history

- **`git blame file`**: for every line, the commit, author and date that last changed it. Great for "why is this
  line here?": blame gives the commit, `git show` gives the commit's message and context. (The name sounds
  accusing; it is really for understanding.)
- **`git log -S "text"`**: the commits that added or removed `text`, the fastest way to find when a function,
  setting or bug was introduced.
- **`git grep "text"`**: search the files of the current version (faster than ordinary search, and aware of what Git
  tracks); `git grep "text" HEAD~10` searches an old version.

Lecture 10 adds `git bisect`, which finds the commit that broke something by binary search (lecture 14 of the
Python course).

## The demo

[`demo.sh`](demo.sh) builds a small history with known dates and authors, then explores it with every command above:
relative references, `log` filters, `show`, all the kinds of `diff`, `blame` and `log -S`.

## Key takeaways

- History is a chain of commits; `HEAD` is where you are, `HEAD~n` goes back n commits.
- `git log --oneline` for an overview; add `--stat`, `-p`, `--author`, `--since`, `-- path`, `--grep`, `-S` to filter.
- `git show <commit>` for one commit; `git show <commit>:<file>` for an old version of a file.
- `git diff` compares working folder, staging area, commits and branches.
- `git blame` and `git log -S` answer "who changed this, when, and why?".

## Exercises

1. In a repository with at least four commits, print the history on one line per commit, then only the last two.
2. Show the commit two before the latest, with only the list of files it changed.
3. Make an edit, stage half of your changes, and compare `git diff`, `git diff --staged` and `git diff HEAD`.
4. Find the commit that introduced a particular word in your files with `git log -S`.
5. Use `git blame` on a file, pick a line, and show the full commit that last changed it.

<details>
<summary>Solutions</summary>

```bash
git log --oneline
git log --oneline -2
git show --stat HEAD~2
git diff            # only the unstaged part
git diff --staged   # only the staged part
git diff HEAD       # both together
git log -S "Contact" --oneline
git blame index.html          # note the short id at the start of a line, e.g. 9deaf6b
git show 9deaf6b
```

</details>

## Official documentation

- [Pro Git, 2.3 Viewing the commit history](https://git-scm.com/book/en/v2/Git-Basics-Viewing-the-Commit-History)
- [Pro Git, 7.1 Revision selection](https://git-scm.com/book/en/v2/Git-Tools-Revision-Selection) (`HEAD~2`, ranges)
- [`git log`](https://git-scm.com/docs/git-log), [`git diff`](https://git-scm.com/docs/git-diff),
  [`git show`](https://git-scm.com/docs/git-show), [`git blame`](https://git-scm.com/docs/git-blame)

[Course index](../../README.md) · Previous: [Lecture 2](../02-first-repository/README.md) ·
Next: [Lecture 4 · Undoing things](../04-undoing-things/README.md)
