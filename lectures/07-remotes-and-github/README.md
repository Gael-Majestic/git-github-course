# Lecture 7 · Remotes and GitHub: clone, push, pull

## In this lecture you will learn

- what a **remote** is, and what `origin` and `origin/main` mean;
- how to put an existing project on GitHub, and how to **clone** one;
- the difference between **fetch**, **pull** and **push**;
- what "ahead" and "behind" mean, and why a push gets **rejected**;
- how to **authenticate** to GitHub (HTTPS with the GitHub CLI, or SSH keys).

## 1. Remotes

So far everything happened in one repository on your computer. A **remote** is another copy of the same repository
somewhere else, usually on GitHub, that you exchange commits with. A repository can have several remotes; by
convention the main one is called **`origin`**.

```text
   YOUR COMPUTER                                              GITHUB (the remote "origin")
 ┌──────────────────────────────────────┐                 ┌──────────────────────────┐
 │ main            ◄── your branch      │   git push ──►  │ main                     │
 │ origin/main     ◄── what you last    │                 │                          │
 │                     SAW of GitHub's  │  ◄── git fetch  │                          │
 │                     main             │                 │                          │
 └──────────────────────────────────────┘                 └──────────────────────────┘
```

`origin/main` is a **remote-tracking branch**: a read-only bookmark in **your** repository recording where `main`
was on GitHub **the last time you talked to it**. It does not update by itself; `git fetch` refreshes it.

## 2. Getting a project onto GitHub, or from it

**An existing project → GitHub**: create an empty repository on github.com (no README, so it has no commits yet),
then:

```bash
git remote add origin https://github.com/you/shop.git    # register the remote under the name "origin"
git push -u origin main                                  # send main; -u remembers origin/main as its "upstream"
```

With the [GitHub CLI](https://cli.github.com/) it is one command: `gh repo create shop --private --source . --push`.

**A project on GitHub → your computer**:

```bash
git clone https://github.com/you/shop.git          # creates the folder shop/, with all history,
cd shop                                             # origin already set, main already tracking origin/main
```

`git remote -v` lists the remotes and their URLs.

## 3. Fetch, pull and push

| Command | Does | Changes your files? |
|---|---|---|
| `git fetch` | download new commits from the remote; update `origin/main` etc. | **no**: safe any time |
| `git pull` | `git fetch` + **merge** `origin/main` into your `main` | yes |
| `git push` | upload your new commits; move the remote's `main` forward | no (changes the remote) |

`git status` then tells you how your branch relates to its upstream:

```text
Your branch is ahead of 'origin/main' by 2 commits.          → you have commits to push
Your branch is behind 'origin/main' by 1 commit.             → there are commits to pull
Your branch and 'origin/main' have diverged,                 → both: pull (merge) first, then push
and have 2 and 1 different commits each, respectively.
```

`git branch -vv` shows the same for every branch.

## 4. Why a push is rejected

Thandi and Ben both cloned the project. Ben pushes first. Now Thandi's `main` and GitHub's `main` have
**diverged**:

```text
 GitHub main:      A ── B ── C (Ben's commit)
 Thandi's main:    A ── B ── D (Thandi's commit)

 Thandi: git push   →  ! [rejected]  main -> main (fetch first)
```

Git refuses because accepting Thandi's push would **throw away** Ben's commit `C`. The fix is always the same:
**integrate first, then push**.

```bash
git pull           # fetch C and merge it with D (resolve conflicts if any, lecture 6)
git push           # now accepted: it contains both C and D
```

```text
 after pull + push:   A ── B ── C ─── M     (M merges C and D)
                             \       /
                              D ────
```

Never "fix" a rejection with `git push --force`: it overwrites the remote and deletes your colleagues' work. (Force
pushing has rare legitimate uses on **your own** branches, after a rebase; lecture 9 explains `--force-with-lease`.)

## 5. Branches on the remote

```bash
git push -u origin feature      # publish a new branch (and track it)
git switch feature              # after a clone or fetch: creates a local branch tracking origin/feature
git push origin --delete old    # delete a branch on the remote
git fetch --prune               # forget remote-tracking branches that no longer exist on the remote
```

## 6. Authentication

GitHub needs to know it is you who pushes (and, for private repositories, who reads).

- **HTTPS with the GitHub CLI (simplest)**: install `gh`, run `gh auth login` and follow the steps in the browser. It
  stores a token in your operating system's credential manager, and Git uses it automatically. Git for Windows also
  includes **Git Credential Manager**, which opens a browser login the first time you push.
- **SSH keys**: create a key pair once per computer, give GitHub the **public** half:

  ```bash
  ssh-keygen -t ed25519 -C "you@example.com"   # creates ~/.ssh/id_ed25519 (private) and id_ed25519.pub (public)
  # GitHub → Settings → SSH and GPG keys → New SSH key → paste the contents of id_ed25519.pub
  ssh -T git@github.com                        # test: "Hi you! You've successfully authenticated"
  git clone git@github.com:you/shop.git        # SSH URLs look like this
  ```

GitHub no longer accepts your account **password** for Git operations. Never share your private key or tokens, never
commit them, and revoke them on GitHub if they leak.

## The demo

[`demo.sh`](demo.sh) plays both sides offline: a **bare repository** in the sandbox stands in for GitHub (a bare
repository is a repository without a working folder, which is exactly what a server stores). Thandi publishes the project,
Ben clones it, both commit; the demo shows `fetch` versus `pull`, "ahead" and "behind", the rejected push and its fix, and
publishing a branch.

## Key takeaways

- A remote is another copy of the repository; `origin` is the conventional name; `origin/main` is your last view of it.
- `git clone` copies a repository with all its history; `git remote add` + `git push -u` publishes an existing one.
- `fetch` only downloads; `pull` = fetch + merge; `push` uploads.
- A rejected push means the remote has commits you do not: pull first, then push. Never force-push shared branches.
- Authenticate with `gh auth login` (HTTPS) or SSH keys; GitHub does not accept passwords for Git.

## Exercises

1. Create a private repository on GitHub and push an existing practice repository to it (`git remote add`, `git push
   -u`), or use `gh repo create --source . --push`.
2. Clone it into a second folder. Commit and push from the clone, then `git fetch` in the first folder and read `git
   status`. Then `git pull`.
3. Make different commits in both folders, push from one, then try to push from the other. Read the message and fix it.
4. Publish a branch with `git push -u origin my-branch` and find it on the GitHub web page.
5. Set up `gh auth login` (or an SSH key) and check with `gh auth status` (or `ssh -T git@github.com`).

<details>
<summary>Solutions</summary>

```bash
gh repo create practice --private --source . --push     # or: git remote add origin <url> && git push -u origin main
cd .. && git clone https://github.com/you/practice.git practice-2 && cd practice-2
echo "from the clone" >> README.md && git commit -am "Edit from the clone" && git push
cd ../practice && git fetch && git status     # "behind 'origin/main' by 1 commit"
git pull

# diverged:
git commit --allow-empty -m "Local work" && git push   # rejected (fetch first)
git pull && git push                                   # merge, then accepted

git switch -c my-branch && git push -u origin my-branch
gh auth status
```

</details>

## Official documentation

- [Pro Git, 2.5 Working with remotes](https://git-scm.com/book/en/v2/Git-Basics-Working-with-Remotes)
- [Pro Git, 3.5 Remote branches](https://git-scm.com/book/en/v2/Git-Branching-Remote-Branches)
- [`git clone`](https://git-scm.com/docs/git-clone), [`git fetch`](https://git-scm.com/docs/git-fetch),
  [`git pull`](https://git-scm.com/docs/git-pull), [`git push`](https://git-scm.com/docs/git-push)
- [GitHub Docs: about authentication to GitHub](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/about-authentication-to-github)
- [GitHub CLI manual](https://cli.github.com/manual/)

[Course index](../../README.md) · Previous: [Lecture 6](../06-merge-conflicts/README.md) ·
Next: [Lecture 8 · Collaborating on GitHub](../08-collaborating-on-github/README.md)
