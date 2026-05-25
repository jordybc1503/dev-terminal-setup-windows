# 05 — Tools reference

Quick reference for every tool installed by this setup.

## Navigation & files

### `eza` — modern `ls`

```bash
ls                  # icons + group dirs first
ll                  # long, with git status per file
la                  # long + hidden
lt                  # tree, depth 2
ltt                 # tree, depth 3
eza --git-ignore    # exclude .gitignored files
eza --long --git-repos   # show repo status in parent dirs
```

### `bat` — syntax-highlighted `cat`

```bash
cat file.py         # aliased: no paging, plain style
catp file.py        # full bat: paging, line numbers, syntax
bat --plain file    # disable decorations
bat --diff file     # show only modified lines
```

### `fd` — modern `find`

```bash
fd pattern                   # recursive, respects .gitignore
fd -e py                     # by extension
fd -t f -t l                 # files + symlinks only
fd --exec wc -l              # run command on results
fd -H pattern                # include hidden
```

### `tree` — directory tree

```bash
tree -L 2                    # limit depth
tree -I 'node_modules|*.log' # ignore patterns
tree -d                      # dirs only
```

### `zoxide` — smart `cd`

```bash
cd partial-name        # jumps to most-used matching dir (aliased from z)
cd -                   # go back
zi                     # interactive: pick from list (fzf)
zoxide query --list    # see ranked database
```

## Search

### `rg` — ripgrep

```bash
rg pattern             # recursive, respects .gitignore, fast
rg -t py pattern       # only Python files
rg -i pattern          # case-insensitive
rg -A 3 -B 3 pattern   # context lines
rg --files | rg foo    # find files by name
rg -l pattern          # only show filenames with matches
```

### `fzf` — fuzzy finder

| Key | Action |
|---|---|
| `Ctrl-R` | Fuzzy history search |
| `Ctrl-T` | Fuzzy file picker (inserts at cursor) |
| `Alt-C` | Fuzzy cd |
| inside fzf: `Ctrl-J/K` | Move |
| inside fzf: `Enter` | Select |
| inside fzf: `Esc` | Cancel |

Pipe into fzf for ad-hoc picking:
```bash
git branch | fzf | xargs git checkout
kubectl get pods | fzf
```

Custom helpers (defined in `.bashrc`):
- `fcd` — fuzzy-pick a directory and `cd` to it (with eza tree preview)
- `fco` — fuzzy-pick a git branch and check it out

## Git

### `git` aliases (shell)

`g`, `gs`, `ga`, `gaa`, `gc`, `gcm`, `gca`, `gco`, `gcb`, `gb`, `gd`, `gds`, `gl`, `gll`, `gp`, `gpl`, `gf`, `gst`, `gsp`.

### `delta` — pretty diffs

Wired in automatically. Inside `git diff` / `git log -p`:
- `n` / `N` — next / previous file
- `q` — quit
- Side-by-side: add `--side-by-side` (or set in `.gitconfig`)

### `lazygit` — terminal UI

```bash
lg                    # or: lazygit
```

Key shortcuts:
- `space` — stage/unstage file
- `c` — commit
- `P` — push, `p` — pull
- `b` — branches view, `s` — stash view, `?` — help
- `Tab` — switch panes

### `gh` — GitHub CLI

```bash
gh auth login                   # first-time setup
gh repo create my-repo --public # create + push
gh pr create                    # create PR for current branch
gh pr checkout 123              # check out a PR locally
gh pr view --web                # open in browser
gh issue list
```

## Data wrangling

### `jq` — JSON

```bash
echo '{"name":"x"}' | jq .name
jq '.items[] | select(.active==true) | .name' file.json
curl -s api/users | jq '.[] | {id, name}'
```

### `yq` — YAML / JSON / XML

```bash
yq '.spec.replicas = 3' deploy.yaml      # in-memory edit
yq -i '.spec.replicas = 3' deploy.yaml   # in-place
yq -p yaml -o json file.yaml             # convert
```

## Editors

| Editor | Strength |
|---|---|
| `nano` | Simplest; shortcuts shown at bottom of screen |
| `micro` | Modern, mouse + clipboard work, intuitive shortcuts |
| `vim` | Powerful, steep learning curve |
| `code` | VS Code from terminal: `code .`, `code file:line` |

`micro` is the best "in between" if nano feels too limited and vim too steep:

```bash
micro file.md                    # Ctrl-S save, Ctrl-Q quit, Ctrl-C/V/X work as expected
```

## System / network

### `btop` — modern `htop`

```bash
btop                    # top-like UI; q to quit
btop -p 1               # focus a specific preset
```

### `wget` — file download

```bash
wget https://example.com/file.tar.gz
wget -c url             # resume partial download
wget -r -np url         # mirror a site (-np = no parent dirs)
```

### `make`

```bash
make                    # run default target
make build              # named target
make -j8 build          # parallel build with 8 jobs
```

## Build / scaffold

`make`, `npm`, `python`, `node`, `docker` — installed previously, not modified by this setup.

## At a glance

```
ls          → eza (with git status)
cat         → bat (syntax highlight)
find        → fd
grep        → rg (ripgrep)
cd          → z (zoxide smart cd)
top / htop  → btop
diff        → delta (inside git)
git UI      → lazygit
JSON        → jq
YAML        → yq
search      → fzf (Ctrl-R / Ctrl-T / Alt-C)
prompt      → starship
edit        → nano / micro / vim / code
```
