# Lecture 1 · Why version control, and setting up Git

## In this lecture you will learn

- the problems version control solves, and what Git gives you;
- the difference between **Git** (a tool on your computer) and **GitHub** (a website that hosts Git
  repositories);
- how Git thinks: a history of **snapshots**;
- how to install and **configure** Git, including keeping your e-mail address private;
- how to get help.

## 1. The problem

Everyone has seen this folder:

```text
report.docx
report_v2.docx
report_v2_final.docx
report_v2_final_REALLY_final.docx
report_v2_final_Thandi_comments.docx
```

Which one is the latest? What changed between v2 and the final one? Who added the paragraph that the
supervisor dislikes, and why? What if two people edit their copies at the same time? What if the laptop is
stolen? With code the problems are worse: programs have hundreds of files, a change in one can break
another, and you need to know exactly which version is running on the server.

**Version control** keeps the complete history of a project: every saved version of every file, who made
each change, when, and why. It lets you:

- go back to any earlier version, or undo one change;
- see exactly what changed between two versions, line by line;
- work on an experiment without disturbing the working version (**branches**, lecture 5);
- combine the work of many people, even on the same files (**merging**, lectures 5 and 6);
- keep copies on several computers, so no single failure loses the project.

## 2. Git and GitHub

```text
   ┌──────────── your computer ────────────┐            ┌──────── github.com ────────┐
   │  your project folder                  │   push ──► │  a copy of the repository  │
   │    + the .git folder: the FULL history│ ◄── pull   │  + issues, pull requests,  │
   │  Git: the program that manages it     │            │    reviews, Actions, Pages │
   └───────────────────────────────────────┘            └────────────────────────────┘
```

- **Git** is a free, open-source program, created in 2005 by Linus Torvalds to manage the Linux kernel. It
  runs on your computer and works **completely offline**.
- **GitHub** is a website (owned by Microsoft) that stores Git repositories online and adds collaboration
  tools around them. GitLab, Bitbucket and Codeberg are alternatives; Git works the same with all of them.

You can use Git without GitHub; GitHub without Git makes no sense.

Git is **distributed**: every copy (**clone**) of a repository contains the **entire** history, not just the
latest files. You can commit, browse history and create branches on a plane; you only need the network to
exchange changes with others.

## 3. How Git thinks: snapshots

Each time you save a version (a **commit**, lecture 2), Git records a **snapshot** of the whole project at that
moment, plus who made it, when, a message explaining why, and a link to the previous snapshot:

```text
  commit 1             commit 2             commit 3
  "first draft"  ◄──── "add chapter 2" ◄─── "fix typos"        ◄── each points to its parent
  ┌───────────┐        ┌───────────┐        ┌───────────┐
  │ intro.md  │        │ intro.md  │        │ intro.md* │      (* changed in this commit)
  │           │        │ ch2.md*   │        │ ch2.md*   │
  └───────────┘        └───────────┘        └───────────┘
```

Unchanged files are not stored again: Git simply points to the copy it already has, so history is
cheap. The chain of commits is the project's history, and you can return to any point in it.

## 4. Installing Git

- **Windows**: download from [git-scm.com](https://git-scm.com/downloads). The installer also gives you
  **Git Bash**, a terminal with the same commands as Linux and macOS (used throughout this course).
- **macOS**: run `git --version` in Terminal; if Git is missing, macOS offers to install it.
- **Linux**: `sudo apt install git` (Debian/Ubuntu) or your distribution's package manager.

Check: `git --version` prints something like `git version 2.51.0`.

You only need a few terminal commands to start: `pwd` (where am I?), `ls` (what is here?), `cd folder`
(go into a folder), `cd ..` (go up), `mkdir name` (make a folder).

## 5. Configuring Git (once per computer)

Every commit records an author name and e-mail. Tell Git who you are:

```bash
git config --global user.name "Thandi Nkosi"
git config --global user.email "thandi@example.com"
git config --global init.defaultBranch main      # name the first branch "main" (lecture 5)
```

> **Privacy tip.** Commit e-mail addresses are **public** once you push to a public repository. GitHub gives
> every account a private "noreply" address (Settings → Emails → *Keep my email address private*), of the form
> `12345678+username@users.noreply.github.com`. Use it as `user.email`, and your real address never appears in
> your commits.

Git reads settings from three levels; a more specific level overrides a more general one:

| Level | Applies to | Stored in | Command |
|---|---|---|---|
| system | every user on the computer | Git's installation folder | `git config --system ...` |
| global | you, in every repository | `~/.gitconfig` (your home folder) | `git config --global ...` |
| local | one repository only | `.git/config` inside it | `git config ...` (inside the repository) |

So you can use your university e-mail in one project and your personal one elsewhere:
`git config user.email "you@university.ac.za"` inside that repository. To see every setting and where it
comes from: `git config --list --show-origin`.

On **Windows**, line endings differ from Linux and macOS (CRLF versus LF). The installer's default,
`core.autocrlf=true`, converts them automatically; keep it.

## 6. Getting help

```bash
git help commit        # the full manual page for a command
git commit -h          # a short summary of its options
```

The [Pro Git book](https://git-scm.com/book/en/v2) is free, official, and excellent.

## The demo

[`demo.sh`](demo.sh) configures Git inside a sandbox (never your real settings), shows the three
configuration levels and how a local setting overrides the global one, and shows that a repository is just a
folder with a `.git` directory inside it.

```console
$ bash lectures/01-why-version-control/demo.sh
```

## Key takeaways

- Version control keeps every version, who changed what, when and why, and lets people work in parallel.
- Git is the tool on your computer; GitHub hosts repositories online and adds collaboration features.
- Git stores history as a chain of snapshots; every clone has the full history.
- Configure `user.name`, `user.email` (consider your GitHub noreply address) and `init.defaultBranch` once.
- Settings have levels: local overrides global overrides system.

## Exercises

1. Install Git and run `git --version`.
2. Set your name, e-mail and default branch globally, then print them with `git config --global --list`.
3. Find your GitHub noreply e-mail address in your GitHub settings, and decide whether to use it.
4. Create a folder, run `git init` in it, and list the contents of the `.git` folder (`ls -a`, then `ls .git`).
5. Inside that repository only, set a different `user.email`, and confirm with `git config user.email` inside and
   outside the repository.

<details>
<summary>Solutions</summary>

```bash
git config --global user.name "Your Name"
git config --global user.email "12345678+you@users.noreply.github.com"
git config --global init.defaultBranch main
git config --global --list

mkdir practice && cd practice
git init
ls -a          # shows .git
ls .git        # HEAD, config, objects, refs, ...
git config user.email "you@university.ac.za"   # local: this repository only
git config user.email                          # inside: the local value
cd .. && git config user.email                 # outside: the global value
```

</details>

## Official documentation

- [Pro Git, 1. Getting started](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)
  (version control, what Git is, first-time setup)
- [`git config`](https://git-scm.com/docs/git-config)
- [GitHub Docs: setting your commit email address](https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-email-preferences/setting-your-commit-email-address)

[Course index](../../README.md) · Next: [Lecture 2 · Your first repository](../02-first-repository/README.md)
