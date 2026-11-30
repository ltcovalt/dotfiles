---
name: pull
description: >-
  Pull the latest remote updates across all active workspace directories that
  are git repositories, safely handling dirty trees, missing upstreams, or
  diverged branches, and report a concise summary. Use when the user invokes
  /pull or asks to pull/update all workspace repositories.
---

# Pull (All Workspace Repositories)

Safely pull the latest updates from upstream across every active workspace
project directory that is a git repository.

## Steps

1. **Discover git repositories**: Inspect every active workspace directory and
   identify those that are git repositories (`git rev-parse --is-inside-work-tree`).
   Note and skip any non-git directories.
2. **Inspect state**: For each git repository, check:
   - Current branch (or detached `HEAD` state)
   - Upstream tracking branch (`git rev-parse --abbrev-ref --symbolic-full-name @{u}`)
   - Working tree cleanliness (`git status --short`)
3. **Pull safely**:
   - Record the current `HEAD` hash before pulling so pulled commits can be
     summarized afterward.
   - Run `git pull --ff-only` in each repository that has an upstream branch.
   - Never discard local changes, force-reset, or create unexpected merge
     commits:
     - **Detached HEAD or no upstream**: Skip pulling and report the state.
     - **Diverged / non-fast-forward**: Do not auto-merge or rebase; report the
       ahead/behind count (`git rev-list --left-right --count @{u}...HEAD`) so
       the user can decide how to reconcile.
     - **Blocked by uncommitted changes**: Leave local changes untouched and
       report the conflict/dirty files.
   - Continue processing all remaining repositories even if one is skipped or
     fails.
4. **Summarize**: Report a concise per-repository summary including:
   - Repository and branch
   - Result (`Updated`, `Already up to date`, `Skipped`, or `Failed` with reason)
   - For updated repositories: number of new commits pulled and a brief
     `git log --oneline <old_head>..HEAD` list
