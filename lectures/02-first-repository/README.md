# Lecture 2 · Your first repository: add, commit, status

## In this lecture you will learn

- how to start a repository and make your first **commit**;
- Git's **three areas**: the working folder, the staging area and the repository;
- the life cycle of a file: untracked, modified, staged, committed;
- how to read `git status`, the command you will type most;
- how to write good **commit messages**, and how to **ignore** files with `.gitignore`.

## 1. Starting a repository

```bash
mkdir website && cd website
git init                      # creates the hidden .git folder: the repository
```

Or start from an existing project on GitHub with `git clone <url>` (lecture 7). Either way, you get a normal
folder with your files, plus the `.git` folder where Git keeps the history.

## 2. The three areas

This is the most important picture in the course. Git separates your work into three places:

```text
 ┌────────────────────┐    git add     ┌────────────────────┐   git commit   ┌────────────────────┐
 │  WORKING FOLDER    │ ─────────────► │  STAGING AREA      │ ─────────────► │  REPOSITORY        │
 │  the files you see │                │  (the "index")     │                │  (.git: history)   │
 │  and edit          │                │  what goes into    │                │  permanent         │
 │                    │                │  the NEXT commit   │                │  snapshots         │
 └────────────────────┘                └────────────────────┘                └────────────────────┘
          ▲                                                                            │
          └────────────────────── git restore / git checkout ──────────────────────────┘
```

- The **working folder** is just your files. Editing them changes nothing in Git's history.
- The **staging area** (also called the **index**) is a draft of your next commit. `git add file` copies the
  file's current content into it.
- `git commit` takes **exactly what is in the staging area** and stores it as a new snapshot in the
  **repository**, with your name, the time and a message.

Why the middle step? Because you often change several things at once, but they belong to different
commits. Staging lets you choose: "these two files fix the bug; that one is a separate idea, I will commit it
next". Small, focused commits make history easy to read and changes easy to undo.

## 3. A file's life cycle

```mermaid
stateDiagram-v2
    [*] --> Untracked: create a new file
    Untracked --> Staged: git add
    Staged --> Committed: git commit
    Committed --> Modified: edit the file
    Modified --> Staged: git add
    Committed --> Untracked: git rm --cached
```

| State | Meaning | `git status` says |
|---|---|---|
| untracked | Git has never been told about this file | `Untracked files:` |
| modified | changed since the last commit, not staged | `Changes not staged for commit:` |
| staged | its current content will go into the next commit | `Changes to be committed:` |
| committed (unmodified) | identical to the last commit | (not listed) |

## 4. The basic workflow

```bash
git status                         # what has changed? (run it all the time)
git add index.html                 # stage one file
git add .                          # or stage everything changed in this folder
git commit -m "Add the home page"  # store the snapshot with a message
git log --oneline                  # the history, one line per commit
```

Reading `git status`:

```text
On branch main
Changes to be committed:                 ← STAGED: goes into the next commit
        new file:   index.html
Changes not staged for commit:           ← MODIFIED: changed, but not staged yet
        modified:   style.css
Untracked files:                         ← NEW: Git is not tracking these
        notes.txt
```

Note that a file can be **both** staged and modified: if you `git add style.css` and then edit it again, the
staging area holds the first version and the working folder the second. `git commit` takes the staged version;
`git add` again to include the newer edits.

Other everyday commands:

- `git diff`: what changed in the working folder, not yet staged; `git diff --staged`: what is staged.
- `git rm file`: delete a file and stage the deletion; `git mv old new`: rename and stage the rename.
- `git add -p`: stage **parts** of a file, choosing change by change (very useful once you are comfortable).

## 5. Good commit messages

Your history is a diary of the project. In six months, `git log` should tell you **what** changed and **why**.

```text
Add a contact form to the home page            ← summary: imperative, about 50 characters, no full stop

Visitors asked for a way to reach us without opening their e-mail
program. The form posts to the existing /contact endpoint; spam
protection follows in a separate commit.       ← body (optional): WHY, wrapped at about 72 characters
```

- Write the summary in the **imperative**, as a command: "Add", "Fix", "Remove" (it completes the sentence "If
  applied, this commit will ... ").
- One logical change per commit. "Fix login bug and update logo and refactor tests" is three commits.
- Avoid "update", "changes", "stuff", "wip": they tell nothing.

`git commit -m "..."` is fine for short messages; `git commit` without `-m` opens your editor for a longer one.

## 6. Ignoring files: `.gitignore`

Some files must **never** be committed: passwords and API keys (`.env`), files your tools generate
(`__pycache__/`, `node_modules/`, `*.log`), and personal editor settings. List patterns in a file called
`.gitignore` at the top of the repository, and commit that file:

```text
# .gitignore
.env              # secrets
*.log             # every file ending in .log
__pycache__/      # a folder (the trailing slash means folder)
build/
!important.log    # an exception: DO track this one
```

Ignored files no longer appear as "untracked" in `git status`, and `git add .` skips them. `.gitignore` only
affects untracked files: a file that is already committed stays tracked until you `git rm --cached` it.
GitHub keeps ready-made [`.gitignore` templates](https://github.com/github/gitignore) for most languages.

> **If you commit a secret by mistake**, assume it is compromised: change the password or revoke the key
> immediately. Deleting it in a later commit does not remove it from history (lecture 10).

## The demo

[`demo.sh`](demo.sh) creates a small website repository and walks through the life cycle: untracked, staged,
committed, modified, partly staged, ignored, deleted and renamed, checking `git status` at every step.

## Key takeaways

- Three areas: working folder → `git add` → staging area → `git commit` → repository.
- `git commit` stores exactly what is staged; stage selectively to make focused commits.
- Run `git status` constantly; read it section by section.
- Commit messages: imperative summary, one logical change, the why in the body.
- Keep secrets and generated files out with `.gitignore`.

## Exercises

1. In a practice repository, create `README.md`, check `git status`, stage and commit it.
2. Edit `README.md`, then create `notes.txt`. Which sections of `git status` list each file?
3. Stage `README.md`, edit it again, and run `git status`. Explain why it appears twice. Commit only the staged
   version, then commit the rest.
4. Create `secret.env` and `debug.log`, then a `.gitignore` that ignores them. Confirm with `git status`.
5. Rewrite these messages properly: "fixed stuff", "Updated the files.", "changes to login and logo".

<details>
<summary>Solutions</summary>

```bash
echo "# Practice" > README.md
git status                       # README.md under "Untracked files"
git add README.md && git commit -m "Add a README"

echo "More text" >> README.md
echo "todo" > notes.txt
git status                       # README.md: "Changes not staged"; notes.txt: "Untracked"

git add README.md
echo "Even more" >> README.md
git status                       # staged version AND newer unstaged edits
git commit -m "Describe the project in the README"
git add README.md && git commit -m "Add usage notes to the README"

touch secret.env debug.log
printf 'secret.env\n*.log\n' > .gitignore
git status                       # only .gitignore is untracked now
```

Messages: "Fix the crash when the cart is empty"; "Add contact details to the README"; split into "Fix login
redirect after logout" and "Replace the logo with the 2026 version".

</details>

## Official documentation

- [Pro Git, 2.2 Recording changes to the repository](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)
- [`git add`](https://git-scm.com/docs/git-add), [`git commit`](https://git-scm.com/docs/git-commit),
  [`git status`](https://git-scm.com/docs/git-status), [`gitignore`](https://git-scm.com/docs/gitignore)
- [GitHub Docs: ignoring files](https://docs.github.com/en/get-started/getting-started-with-git/ignoring-files)

[Course index](../../README.md) · Previous: [Lecture 1](../01-why-version-control/README.md) ·
Next: [Lecture 3 · Exploring history](../03-exploring-history/README.md)
