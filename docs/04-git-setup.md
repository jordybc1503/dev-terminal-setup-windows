# 04 — Git setup

The `~/.gitconfig` in this repo gives you sane defaults, useful aliases, and **delta** as a syntax-highlighted diff viewer.

## Required: set your name + email

The repo version of `configs/gitconfig` has placeholders. After applying it, set yours:

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
```

## Defaults applied

### Behavior

```ini
[init]
    defaultBranch = main          # new repos default to "main"

[pull]
    rebase = true                 # rebase instead of merge on pull

[push]
    default = current             # only push the current branch
    autoSetupRemote = true        # `git push` on new branches sets upstream automatically
    followTags = true             # push annotated tags with their commits

[fetch]
    prune = true                  # remove refs to deleted remote branches
    pruneTags = true

[rebase]
    autoStash = true              # auto-stash dirty tree before rebase
    autoSquash = true             # honour `fixup!` / `squash!` commits

[merge]
    conflictstyle = zdiff3        # show common ancestor in conflicts

[diff]
    colorMoved = default
    algorithm = histogram         # better diff layout for refactors

[rerere]
    enabled = true                # remember conflict resolutions
```

### Delta integration

```ini
[core]
    pager = delta

[interactive]
    diffFilter = delta --color-only

[delta]
    navigate = true               # n/N to jump between files in diff
    line-numbers = true
    syntax-theme = Catppuccin-mocha
    hyperlinks = true             # file:line clickable in modern terminals
```

After this:

- `git diff` shows side-by-side, syntax-highlighted
- `git log -p` is paged through delta
- `git add -p` keeps native interactive output but with colors

### VS Code as merge / diff tool

```ini
[merge]
    tool = vscode
[mergetool "vscode"]
    cmd = code --wait --merge $REMOTE $LOCAL $BASE $MERGED

[diff]
    tool = vscode
[difftool "vscode"]
    cmd = code --wait --diff $LOCAL $REMOTE
```

Run with `git mergetool` / `git difftool`.

## Aliases

```ini
[alias]
    st       = status -sb
    co       = checkout
    cob      = checkout -b
    br       = branch
    ci       = commit
    ca       = commit --amend
    can      = commit --amend --no-edit
    lg       = log --oneline --graph --decorate -20
    lga      = log --oneline --graph --decorate --all
    last     = log -1 HEAD --stat
    d        = diff
    ds       = diff --staged
    dt       = difftool
    current  = rev-parse --abbrev-ref HEAD
    publish  = !git push -u origin $(git current)
    cleanup  = !git branch --merged | grep -vE '^\\*|main|master|develop' | xargs -r git branch -d
    sl       = stash list
    sp       = stash pop
    undo     = reset --soft HEAD~1     # uncommit, keep changes staged
    unstage  = restore --staged
    discard  = checkout --
    wip      = !git add -A && git commit -m 'WIP'
    save     = !git add -A && git commit -m 'SAVEPOINT'
    amend    = commit --amend --no-edit
    find     = "!git log --pretty=format:'%C(yellow)%h %Cblue%ad %Creset%s%Cgreen [%cn] %Cred%d' --decorate --date=short --grep"
    new      = !git log --oneline --no-decorate main..HEAD
```

Use them via either `git <alias>` or the bash shortcut `g <alias>` (e.g. `g st`, `g lg`).

## Global gitignore

`~/.gitignore_global` (set via `core.excludesfile`) catches OS noise everywhere:

```
.DS_Store
Thumbs.db
desktop.ini
*.log
.vscode/
.idea/
*.swp
.env.local
```

So you never accidentally commit a `.DS_Store` no matter what repo you're in.

## Verifying

```bash
git config --global --get core.pager        # → delta
git config --global --get init.defaultBranch  # → main
git config --global --get-regexp '^alias\.'   # → all aliases
```

→ next: **[05-tools-reference.md](05-tools-reference.md)**
