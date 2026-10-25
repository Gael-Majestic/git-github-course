# Git and GitHub

[![CI](https://github.com/Gael-Majestic/git-github-course/actions/workflows/ci.yml/badge.svg)](https://github.com/Gael-Majestic/git-github-course/actions/workflows/ci.yml)

A practical course on version control with **Git** and collaboration on **GitHub**, from your first commit
to pull requests, rebasing, recovering from mistakes, and how Git works inside. Every idea is explained with
diagrams of what happens to your files and history, and every lecture has a **`demo.sh`** that runs the
commands it teaches in a throwaway sandbox repository and checks the result, so you can watch Git work
step by step.

## Syllabus

| # | Lecture | Key ideas |
|---|---|---|
| 1 | [Why version control, and setting up Git](lectures/01-why-version-control/README.md) | what version control solves, Git vs GitHub, snapshots, configuration levels, a private commit e-mail |
| 2 | [Your first repository](lectures/02-first-repository/README.md) | the three areas (working folder, staging area, repository), file life cycle, `git status`, commit messages, `.gitignore` |
| 3 | [Exploring history](lectures/03-exploring-history/README.md) | the commit chain, `HEAD~n`, `git log` filters, `git show`, every kind of `git diff`, `git blame`, `git log -S` |
| 4 | [Undoing things](lectures/04-undoing-things/README.md) | `restore`, `--amend`, `revert` vs `reset`, `--soft`/`--mixed`/`--hard` pictured, the reflog safety net, the golden rule |
| 5 | [Branches and merging](lectures/05-branches-and-merging/README.md) | a branch as a label, `HEAD`, `switch`, fast-forward vs three-way merges, `log --graph`, detached HEAD |
| 6 | [Merge conflicts](lectures/06-merge-conflicts/README.md) | why they happen, reading conflict markers, resolve-add-commit, `merge --abort`, `--ours`/`--theirs`, preventing conflicts |
| 7 | [Remotes and GitHub](lectures/07-remotes-and-github/README.md) | `origin` and `origin/main`, clone, fetch vs pull vs push, ahead/behind, the rejected push, HTTPS and SSH authentication |
| 8 | [Collaborating on GitHub](lectures/08-collaborating-on-github/README.md) | GitHub flow, pull requests and code review, issues, forks and `upstream`, merge vs squash vs rebase, branch protection |
| 9 | [Rebase, stash, cherry-pick and tags](lectures/09-rebase-stash-cherry-pick-and-tags/README.md) | stash, rebase vs merge, rebase conflicts, interactive rebase, `--force-with-lease`, cherry-pick, tags and semantic versioning |
| 10 | [Git internals and good practice](lectures/10-internals-and-good-practice/README.md) | blobs, trees, commits and hashes, refs as files, `git bisect`, secrets in history, large files, line endings, a cheat sheet |

## How to use this course

1. Install Git from [git-scm.com](https://git-scm.com/downloads) (on Windows this includes **Git Bash**,
   the terminal used in this course). Check with `git --version`.
2. Read a lecture, then run its demo and read the output next to the text:

   ```bash
   bash lectures/01-why-version-control/demo.sh
   bash run-all.sh                     # every demo, in order
   ```

3. Then do the exercises **in a practice repository of your own** (`mkdir practice && cd practice && git init`).
   Git is learned with the fingers: type the commands.

The demos are safe: each one works in a temporary folder and points Git's settings there too, so they never
touch your own configuration or repositories, and they delete everything when they finish.

All demos run automatically on Linux and Windows on every change (see the CI badge), and the scripts are
checked with ShellCheck.

## Official documentation

- [Pro Git](https://git-scm.com/book/en/v2), the free official book by Scott Chacon and Ben Straub
- [Git reference manual](https://git-scm.com/docs)
- [GitHub Docs](https://docs.github.com/en) and [GitHub Skills](https://skills.github.com/) (interactive courses)

## How this was built

Prepared with the help of Claude Code (Anthropic); reviewed and run by me.

## Licence

[MIT](LICENSE) © 2026 Kalala Gaël Kapia
