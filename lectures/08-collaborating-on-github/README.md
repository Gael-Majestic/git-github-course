# Lecture 8 · Collaborating on GitHub: pull requests, reviews and forks

## In this lecture you will learn

- the **GitHub flow**: the simple branch-based workflow most teams use;
- what a **pull request** is, its life cycle, and how **code review** works;
- how **issues** connect to commits and pull requests;
- how to contribute to someone else's project with a **fork**, and keep the fork up to date;
- the three ways GitHub can merge a pull request, and **branch protection**.

## 1. The GitHub flow

```mermaid
flowchart LR
    I["1. an issue<br/>describes the work"] --> B["2. create a branch<br/>from main"]
    B --> C["3. commit and push<br/>small steps"]
    C --> P["4. open a pull request"]
    P --> R["5. review and<br/>automated checks (CI)"]
    R -- changes requested --> C
    R -- approved, checks green --> M["6. merge into main"]
    M --> D["7. delete the branch;<br/>deploy"]
```

The rules are few: **`main` is always working and deployable**; all work happens on branches; every change reaches
`main` through a reviewed pull request.

## 2. Pull requests

A **pull request** (PR; GitLab calls it a *merge request*) is a request to merge one branch into another, plus a
page to discuss it. It shows:

- the **description**: what the change does and why, how it was tested, screenshots for visual changes;
- the **commits** and the **diff** ("Files changed");
- **checks**: results of automated tests and linters run by GitHub Actions on every push to the branch;
- the **conversation**: comments, reviews, and the decision to merge.

```bash
git switch -c contact-form
# ... commit ...
git push -u origin contact-form
gh pr create --title "Add a contact form" --body "Closes #12. Tested in Firefox and Chrome."
```

(Or open it on github.com: after a push GitHub shows a "Compare & pull request" button.) While the PR is open, **every new
push to the branch updates it**, so addressing review comments is just: commit, push.

Keep pull requests **small and focused**: a 50-line PR gets a careful review in ten minutes; a 2,000-line PR gets "looks good
to me" and hides bugs. Open a **draft** PR early to get feedback on direction before the work is finished.

## 3. Code review

Reviewers read the diff and leave comments on specific lines, then submit a review:

- **Comment**: questions or remarks, no verdict;
- **Approve**: ready to merge;
- **Request changes**: must be addressed before merging.

GitHub's **suggestions** let a reviewer propose an exact replacement for a line, which the author applies with one click.
Good reviews are about the code, not the person: explain **why** ("this loop is O(n²); a set would make it O(n)"), separate
must-fix from nice-to-have, and say what is good too. As an author, answer every comment (with a change or an explanation)
and do not take it personally: review is how teams share knowledge and catch mistakes.

## 4. Issues

**Issues** track bugs, feature requests and tasks. Each has a number (`#12`). Write a good one: what you expected, what
happened, steps to reproduce, versions.

Link work to issues with keywords in a commit message or PR description: `Closes #12`, `Fixes #12` or `Resolves #12`
closes the issue automatically when the PR is merged into the default branch; `#12` alone just links it. Labels,
milestones, assignees and **Projects** (boards) organise larger efforts.

## 5. Forks: contributing to other people's projects

You cannot push to a repository you do not have write access to (an open-source project, a classmate's repository). A
**fork** is your own copy of it on GitHub, to which you **can** push:

```text
   upstream (the original):  github.com/owner/project
          │  1. Fork (button on GitHub, or: gh repo fork owner/project)
          ▼
   origin (your fork):       github.com/you/project      ◄── 3. push your branch here
          │  2. clone
          ▼
   your computer             (remotes: origin = your fork, upstream = the original)

   4. open a pull request from you/project:branch  →  owner/project:main
```

```bash
gh repo fork owner/project --clone          # fork + clone + add the "upstream" remote, in one step
git switch -c fix-typo
# ... commit ...
git push -u origin fix-typo
gh pr create --repo owner/project
```

**Keeping your fork up to date** (the original moves on while you work):

```bash
git switch main
git fetch upstream
git merge upstream/main         # bring the original's new commits into your main
git push origin main            # and update your fork on GitHub (or click "Sync fork" on GitHub)
```

Read the project's `CONTRIBUTING.md` before you start, and for anything bigger than a typo, open an issue first to check that
the maintainers want the change.

## 6. Merging a pull request: three buttons

GitHub offers three ways to merge, and they produce different histories:

```text
 the PR branch:   main: A ── B          feature: B ── C ── D (two commits)

 Create a merge commit:   A ── B ─────────── M         all commits kept, plus a merge commit;
                                \           /          the branch's history stays visible
                                 C ──── D

 Squash and merge:        A ── B ── S                  C and D combined into ONE new commit S;
                                                       a tidy main with one commit per PR

 Rebase and merge:        A ── B ── C' ── D'           the commits replayed on top of main, no merge commit
                                                       (new ids; lecture 9 explains rebasing)
```

Many teams choose **squash and merge**: each PR becomes one commit on `main` whose message describes the whole change, and the
messy "fix typo" commits from the branch disappear. Repository settings can allow or forbid each method.

## 7. Protecting `main`

**Branch protection rules** (Settings → Branches, or the newer "rulesets") make the GitHub flow mandatory:

- require a pull request before merging (no direct pushes to `main`);
- require one or more **approving reviews**, optionally from **code owners** (people listed in a `CODEOWNERS` file for
  parts of the code);
- require **status checks** (CI) to pass;
- require the branch to be up to date with `main` before merging;
- block force pushes and deletion.

Together with GitHub Actions (see the companion course
[github-actions-cicd-course](https://github.com/Gael-Majestic/github-actions-cicd-course)), this means nothing reaches `main`
without a review and green tests.

## The demo

[`demo.sh`](demo.sh) re-enacts, offline, what GitHub does behind the buttons: an `upstream` project and a contributor's fork
(both bare repositories), a branch with two commits pushed to the fork, the maintainer "merging the pull request" first with a
merge commit and then (for a second PR) with a squash merge, and the contributor syncing the fork afterwards.

## Key takeaways

- GitHub flow: branch from `main`, push, open a pull request, review + CI, merge, delete the branch.
- A pull request is a branch plus a discussion; new pushes update it. Keep PRs small.
- Review with specific, kind, explained comments; Approve, Comment or Request changes.
- `Closes #12` in a PR description closes the issue on merge.
- Forks let you contribute without write access: `origin` = your fork, `upstream` = the original; sync regularly.
- Merge commit, squash, or rebase: three different histories. Protect `main` with required reviews and checks.

## Exercises

1. In one of your repositories, create an issue "Add a licence". Then create a branch, add a `LICENSE` file, push, and open a
   pull request whose description says `Closes #<number>`. Merge it and check that the issue closed.
2. Ask a friend (or use a second account) to review a pull request with a line comment and a suggestion; apply the suggestion.
3. Fork a public practice repository (for example
   [`octocat/Spoon-Knife`](https://github.com/octocat/Spoon-Knife)), clone it, add the `upstream` remote, and push a branch to
   your fork.
4. Merge two pull requests in a test repository, one with "Create a merge commit" and one with "Squash and merge". Compare
   `git log --oneline --graph`.
5. Add a branch protection rule to a test repository that requires a pull request before merging, and try to push to `main`
   directly.

<details>
<summary>Solutions (outline)</summary>

```bash
gh issue create --title "Add a licence" --body "We need an MIT licence."      # note the number, e.g. #1
git switch -c add-licence && cp ~/some/LICENSE . && git add LICENSE && git commit -m "Add the MIT licence"
git push -u origin add-licence
gh pr create --title "Add the MIT licence" --body "Closes #1"
gh pr merge --squash --delete-branch                                        # the issue closes automatically

gh repo fork octocat/Spoon-Knife --clone && cd Spoon-Knife
git remote -v                                                               # origin = your fork, upstream = octocat
git switch -c my-change && echo hi >> index.html && git commit -am "Say hi" && git push -u origin my-change

git pull && git log --oneline --graph      # after the two merges: one merge commit, one single squashed commit
git push origin main                       # with protection on: "protected branch hook declined"
```

</details>

## Official documentation

- [GitHub Docs: GitHub flow](https://docs.github.com/en/get-started/using-github/github-flow)
- [GitHub Docs: about pull requests](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/about-pull-requests)
- [GitHub Docs: reviewing proposed changes](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/reviewing-changes-in-pull-requests/reviewing-proposed-changes-in-a-pull-request)
- [GitHub Docs: linking a pull request to an issue](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue)
- [GitHub Docs: fork a repository](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/fork-a-repo)
- [GitHub Docs: about merge methods](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/about-merge-methods-on-github)
- [GitHub Docs: about protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches)
- [Pro Git, 6. GitHub](https://git-scm.com/book/en/v2/GitHub-Account-Setup-and-Configuration)

[Course index](../../README.md) · Previous: [Lecture 7](../07-remotes-and-github/README.md) ·
Next: [Lecture 9 · Rebase, stash, cherry-pick and tags](../09-rebase-stash-cherry-pick-and-tags/README.md)
