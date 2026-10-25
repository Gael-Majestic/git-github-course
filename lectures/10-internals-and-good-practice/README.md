# Lecture 10 · Git internals and good practice

## In this lecture you will learn

- what is really inside `.git`: **blobs**, **trees**, **commits** and **refs**;
- why every object is named by a **hash** of its content, and what that guarantees;
- that a branch is just a small file holding a commit id;
- `git bisect`: finding the commit that introduced a bug, by binary search;
- the good habits that keep repositories healthy: secrets, large files, line endings, and a cheat sheet.

## 1. Inside `.git`

Git is, at its core, a simple **database of objects**, each stored under a name computed from its content. There are four
kinds:

| Object | Stores | Like |
|---|---|---|
| **blob** | the content of one file (no name, no date) | a file's bytes |
| **tree** | a list of names → blobs and sub-trees (with permissions) | a folder listing |
| **commit** | one tree (the snapshot), parent commit(s), author, committer, dates, message | a labelled photo of the project |
| **tag** (annotated) | a pointer to a commit, with a name, tagger and message | a label on a photo |

```text
   commit 98213b2 ─────────────► tree 4f2c... ─┬─ "index.html" ─► blob 7a1e...  ("<h1>Welcome</h1>...")
   author, date, message                       ├─ "main.css"   ─► blob 3b18...  ("body { margin: 0 }")
   parent: 23c4ada ──► (the previous commit,   └─ "img/"       ─► tree 9d0f... ─ "logo.png" ─► blob c2e4...
                        with its own tree)
```

A commit does not store differences: it points to a **tree**, which is a full snapshot. Files that did not change are simply
the same blob, referenced again: that is why history is cheap (lecture 1).

## 2. Names from content: hashes

Every object's name is a **hash** (SHA-1, 40 hexadecimal characters; newer repositories can use SHA-256) of its content:

```console
$ echo "hello" | git hash-object --stdin
ce013625030ba8dba906f756967f9e9ca394464a
```

This is computed, not random: **the same content always gives the same id**, on any computer, in any repository. Consequences:

- **Deduplication**: ten identical files are stored once.
- **Integrity**: change one byte of a file and its blob id changes, so the tree's id changes, so the commit's id changes, and
  every later commit's id too (each contains its parent's id). History cannot be altered silently: this is why rewriting
  history (lectures 4 and 9) always produces **new** ids.
- **Speed**: comparing two huge trees is just comparing two ids.

`git cat-file -t <id>` prints an object's type; `git cat-file -p <id>` prints its content.

## 3. Refs: branches and HEAD are tiny files

A **branch** is a file in `.git/refs/heads/` that contains one commit id. That is all:

```console
$ cat .git/refs/heads/main
98213b2a6c0b5f6b2f1cb1e3d8e4a5f7c6d9e0a1
$ cat .git/HEAD
ref: refs/heads/main          ← HEAD names the current branch
```

Committing writes new objects, then rewrites that one line in the branch file. Creating a branch writes a new 41-byte file. This
is why branches are instant and free (lecture 5), and why "losing" a branch loses only a label: the commits are still in the
object database (and in the reflog, lecture 4).

## 4. `git bisect`: which commit broke it?

The tests passed at version 1.0 and fail today, 200 commits later. Which commit broke them? `git bisect` finds it by **binary
search** (lecture 14 of the Python course): it checks out the commit halfway between a known good and a known bad commit, you say
"good" or "bad", and it halves the range again. 200 commits need about **8** steps.

```bash
git bisect start
git bisect bad                 # the current commit is broken
git bisect good v1.0.0         # this one was fine
# Git checks out a commit in the middle: test it, then
git bisect good                # or: git bisect bad     ... repeat until Git names the first bad commit
git bisect reset               # go back to where you started
```

If a command can tell good from bad (a test suite, a script that exits 0 or 1), Git can do the whole search alone:

```bash
git bisect run python -m pytest tests/test_checkout.py
```

## 5. Good practice

**Commits**
- Small, focused commits with clear messages (lecture 2); commit early and often on branches.
- Never commit generated files (build output, `node_modules/`, `__pycache__/`): list them in `.gitignore`.

**Secrets**
- Never commit passwords, API keys, tokens or private keys. Keep them in environment variables or a `.env` file listed in
  `.gitignore`, and commit a `.env.example` with fake values instead.
- If a secret is committed, **assume it is stolen**: revoke or rotate it **first**. Deleting it in a new commit is not enough:
  it is still in history (the demo proves it). Removing it from history needs a rewrite with
  [`git filter-repo`](https://github.com/newren/git-filter-repo) and a force push, and copies may already exist in clones and forks.
- GitHub **secret scanning** and **push protection** detect many kinds of keys and can block the push; turn them on.

**Large files**
- Git keeps every version of every file forever; a 500 MB video committed ten times is 5 GB in every clone. GitHub rejects files
  over 100 MB. Use [Git LFS](https://git-lfs.com/) for large binaries, or keep them out of Git.

**Line endings**
- Windows uses CRLF line endings, Linux and macOS LF. A `.gitattributes` file makes the repository consistent for everyone,
  for example `*.sh text eol=lf` keeps shell scripts runnable on every system (this course's repository does exactly this).

**Repository hygiene on GitHub**
- A `README.md` (what it is, how to install and run it), a `LICENSE`, a `.gitignore`, and for team projects `CONTRIBUTING.md` and
  `CODEOWNERS`.
- Protect `main` and require reviews and CI (lecture 8); keep dependencies updated with **Dependabot**; publish documentation with
  **GitHub Pages**; automate tests and releases with **GitHub Actions**.
- Your **profile README** (a repository named exactly like your username) is your public front page.

## 6. Cheat sheet

| Task | Command |
|---|---|
| start | `git init` · `git clone <url>` |
| what changed? | `git status` · `git diff` · `git diff --staged` |
| save | `git add <file>` · `git commit -m "Message"` |
| history | `git log --oneline --graph --all` · `git show <id>` · `git blame <file>` |
| undo | `git restore <file>` · `git restore --staged <file>` · `git commit --amend` · `git revert <id>` · `git reset --soft/--hard <id>` |
| branches | `git switch -c <name>` · `git switch <name>` · `git merge <name>` · `git branch -d <name>` |
| remotes | `git remote -v` · `git fetch` · `git pull` · `git push -u origin <branch>` |
| tidy | `git stash` / `git stash pop` · `git rebase main` · `git rebase -i HEAD~3` · `git push --force-with-lease` |
| releases | `git tag -a v1.0.0 -m "..."` · `git push origin --tags` · `gh release create v1.0.0` |
| rescue | `git reflog` · `git bisect` · `git merge --abort` · `git rebase --abort` |

## The demo

[`demo.sh`](demo.sh) computes blob ids and shows they depend only on content; walks from a commit to its tree to its blobs with `git
cat-file`; shows that branches and `HEAD` are small files; runs `git bisect run` to find the commit that broke a test among sixteen
commits; and proves that a secret deleted in a later commit is still in the history.

## Key takeaways

- Git stores blobs (content), trees (folders) and commits (snapshots with parents), each named by a hash of its content.
- Same content, same id; any change gives new ids all the way up, which is what makes history tamper-evident.
- Branches and `HEAD` are tiny files pointing to commits.
- `git bisect` (or `git bisect run <test>`) finds the commit that introduced a bug in a handful of steps.
- Keep secrets out (and rotate them if they leak), keep large files out or in LFS, fix line endings with `.gitattributes`.

## Exercises

1. Run `echo "hello" | git hash-object --stdin` on your computer. Is the id the same as in this lecture? Why?
2. In a repository, run `git cat-file -p HEAD`, then `-p` on the tree id it shows, then on one blob id.
3. Look at `.git/HEAD` and `.git/refs/heads/`. Create a branch and look again.
4. Make ten commits where one of them "breaks" a file (for example removes a line a script checks for), and find it with `git
   bisect run`.
5. Commit a fake secret, delete it in the next commit, and find it again in history with `git log -S` or `git show`.

<details>
<summary>Solutions</summary>

```bash
echo "hello" | git hash-object --stdin    # ce013625...: the id depends only on the content ("blob 6\0hello\n")
git cat-file -p HEAD                       # shows "tree <id>", "parent <id>", author, message
git cat-file -p <tree-id>                  # lines: mode, type, id, name
git cat-file -p <blob-id>                  # the file's content
cat .git/HEAD && ls .git/refs/heads && git branch test && ls .git/refs/heads

git bisect start HEAD <good-id>            # bad first, then good
git bisect run sh -c 'grep -q "important line" config.txt'
git bisect reset

echo "API_KEY=12345" > config.txt && git add . && git commit -m "Add config"
git rm config.txt && git commit -m "Remove config"
git log -S "API_KEY" --oneline             # both commits: it is still in history
```

</details>

## Official documentation

- [Pro Git, 10. Git internals](https://git-scm.com/book/en/v2/Git-Internals-Plumbing-and-Porcelain) (objects, references)
- [Pro Git, 7.10 Debugging with Git (bisect)](https://git-scm.com/book/en/v2/Git-Tools-Debugging-with-Git)
- [`git cat-file`](https://git-scm.com/docs/git-cat-file), [`git hash-object`](https://git-scm.com/docs/git-hash-object),
  [`git bisect`](https://git-scm.com/docs/git-bisect), [`gitattributes`](https://git-scm.com/docs/gitattributes)
- [GitHub Docs: removing sensitive data from a repository](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
- [GitHub Docs: about secret scanning](https://docs.github.com/en/code-security/secret-scanning/introduction/about-secret-scanning)
- [GitHub Docs: about large files on GitHub](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github)

[Course index](../../README.md) · Previous: [Lecture 9](../09-rebase-stash-cherry-pick-and-tags/README.md)
