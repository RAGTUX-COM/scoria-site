---
title: Git in a vault
description: Committing, pulling and pushing a vault from Scoria's command palette, syncing it on a timer, and why Git waits for your permission in each vault on each computer.
---

# Git in a vault

If your vault is a Git repository, Scoria can commit, pull and push it with the Git you have
installed. The vault has to be the top folder of the repository, and Git has to be version
2.27 or later. Scoria does not set up a repository or a remote for you.

## Git asks first

**Git is off in every vault until you allow it, once for each vault on each computer.** This
is new in 0.9.0, and it includes vaults that Scoria synced before: they stop syncing until you
answer.

To answer, run **Git: Allow Git in this vault...** from the command palette. The first Git
command you run in a vault asks the same question. **Git: Stop allowing Git in this vault**
takes the answer back.

Scoria asks because a repository can name programs for Git to run, such as hooks and filters.
A vault somebody sent you could bring its own, and with sync on a timer they would run without
a click. Allow Git only in vaults you trust. Your answer also covers later changes to the
repository's configuration, including ones that arrive through a file sync.

The answer is kept on your computer, not in the vault. A vault you move, rename or copy asks
again.

## The commands

| Command | What it does |
|---|---|
| **Git: Copy status** | Copies the output of `git status` to the clipboard |
| **Git: Copy diff** | Copies the staged and unstaged changes to tracked files |
| **Git: Commit all changes** | Commits everything that changed |
| **Git: Pull** | Fetches from the branch's upstream and merges |
| **Git: Push** | Pushes the branch |
| **Git: Commit and sync** | Commits, pulls, then pushes |

Commits take every change that `.gitignore` does not leave out. If you do not want your open
tabs and panes in the history, add `.obsidian/workspace.json` to it.

## Syncing on a timer

To commit and sync every 15 minutes, run this in the vault's folder, then open the vault
again:

```shell
git config --local scoria.autoSyncMinutes 15
```

`0` turns it off. If Git is not allowed in the vault yet, a notice says so when it opens, and
nothing syncs.

## When a pull conflicts

If you and somebody else changed the same lines, the merge stops and a notice names the notes
in conflict. Nothing is pushed. Edit the notes to settle the conflict, then finish in a
terminal with `git add` and `git commit`, or undo the merge with `git merge --abort`. Scoria
does not commit, pull or push until you have done one of the two.

## Repositories inside the vault

A folder in the vault with a `.git` of its own, such as a clone or a submodule, is left out of
commits, and the notice names it. Commit its changes from a terminal. To stop it being named,
add the folder to `.gitignore`.

## Next

- [Managing notes](/docs/app/manage/)
- [Scoria plugins](/docs/plugins/), which wait for your permission too
