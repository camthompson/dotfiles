# dotfiles

![screenshot](screenshot.png)

My macOS terminal setup. Everything is themed with [Catppuccin Mocha](https://github.com/catppuccin/catppuccin) and managed as symlinks from this repo into `~` and `~/.config/`. Catppuccin themes are pulled in as git submodules and applied automatically by the setup script.

## What's Included

| Tool | Description |
|------|-------------|
| [Ghostty](https://ghostty.org) | GPU-accelerated terminal emulator |
| [zsh](https://www.zsh.org) | Shell with [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting), history-substring-search, and tab completions |
| [Starship](https://starship.rs) | Minimal, fast prompt with git status, Kubernetes context, and AWS profile |
| [tmux](https://github.com/tmux/tmux) | Terminal multiplexer (prefix `C-y`, integrated with vim-tmux-navigator) |
| [Neovim](https://neovim.io) | Editor with a self-managed [lazy.nvim](https://github.com/folke/lazy.nvim) config -- Copilot, fzf-lua, neo-tree, harpoon, and ~60 plugin configs |
| [Git](https://git-scm.com) | Configured with delta for diffs, lazygit for TUI, and extensive aliases |
| [lazygit](https://github.com/jesseduffield/lazygit) | Terminal UI for git operations |
| [delta](https://github.com/dandavison/delta) | Syntax-highlighted git diffs, blame, and merge conflicts |
| [bat](https://github.com/sharkdp/bat) | `cat` replacement with syntax highlighting and git integration |
| [eza](https://github.com/eza-community/eza) | Modern `ls` replacement with git status and icons |
| [fzf](https://github.com/junegunn/fzf) | Fuzzy finder -- integrated into file, branch, PR, and process selection |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Fast code search, paired with fzf for interactive grep |
| [atuin](https://github.com/atuinsh/atuin) | SQLite-backed shell history with fuzzy search and context filtering |
| [mise](https://mise.jdx.dev) | Runtime version manager and per-directory env vars (replaces asdf + direnv) |
| [yazi](https://github.com/sxyazi/yazi) | Terminal file manager with vim keybindings and image previews |
| [glow](https://github.com/charmbracelet/glow) | Markdown renderer for the terminal (Catppuccin themed via [glamour](https://github.com/catppuccin/glamour)) |
| [chafa](https://hpjansson.org/chafa/) | Terminal image viewer (used by the `p` preview command and yazi) |
| [btop](https://github.com/aristocratos/btop) | System and process monitor |

## Key Aliases

These are defined in [`zshrc`](zshrc). A curated selection of the ones you'll use most:

| Alias | What it does |
|-------|-------------|
| `v` | Opens Neovim (`nvim`) |
| `vp` | Fuzzy-find a file with preview, open in Neovim |
| `g` | Git shorthand -- bare `g` runs `git status -s`; `g <args>` passes through to git |
| `gfo` | Fuzzy-find a git branch and check it out |
| `ghpr` | Fuzzy-find a GitHub PR, preview it, open in browser |
| `ghco` | Fuzzy-find a GitHub PR and check it out locally |
| `l` / `ll` / `la` | List files with `eza` (git status + icons; `ll` = long, `la` = all) |
| `y` | Open yazi file manager (cd to last directory on exit) |
| `z` | Fuzzy directory jump (fd + fzf) |
| `rgf` / `rgp` | Fuzzy file search / fuzzy content search with bat preview |
| `p <file>` | Preview a file -- markdown via glow, images via chafa, code via bat (opens in tmux popup when available) |
| `pfk` | Fuzzy-find a running process and kill it |
| `work` | Start (or reattach to) the work tmux session with gh-dash and repo windows driven by `$WORK_REPOS` |
| `cl <name> [prompt]` | Open or reopen a named Claude Code session in a tmux window of the same name; `clw`/`clr <ticket>` are prompt shortcuts, `cli`/`clp` pick a Linear issue or GitHub PR with fzf first, `ct` starts a scratch session it names itself (see [Claude sessions](#claude-sessions)) |
| `..` / `...` / `....` | Navigate up 1, 2, or 3 directories |
| `cheatsheet` | Print the Claude session commands and tmux shortcuts above, rendered with glow |

### Git aliases

The most common git aliases are in [`gitconfig`](gitconfig). Highlights:

| Alias | Command |
|-------|---------|
| `g a` | `git add` |
| `g au` | `git add -u` |
| `g b` | `git branch` |
| `g c` | `git commit --verbose` |
| `g d` / `g dc` | `git diff` / `git diff --cached` |
| `g f` / `g fa` | `git fetch` / `git fetch --all` |
| `g l` / `g la` | `git log --oneline` / `--all` |
| `g o` / `g ob` | `git checkout` / `git checkout -b` |
| `g p` | `git push` |
| `g u` | `git pull` |
| `g sh` / `g sp` | `git stash` / `git stash pop` |

See [`gitconfig`](gitconfig) for the full list (~40 aliases).

## Claude sessions

`cl` (in [`zsh/func/cl`](zsh/func/cl)) starts Claude Code sessions you can find again. The first word is a short slug that becomes both the tmux window name and the Claude session name, so the window title stays put and `claude --resume` knows the session by the same word. A bare number is a ticket and expands to `wrk-<number>`, the ticket's work session. Any further words are the prompt.

A slug starts with a prefix that says what the session is for:

| Prefix | The session produces | Example |
|---|---|---|
| `wrk-` | a diff | `wrk-2108`, `wrk-py-pin` |
| `rvw-` | a verdict on someone's work | `rvw-2108`, `rvw-gemyn-41` |
| `ask-` | an answer, no changes | `ask-5xxs` |
| `doc-` | a document | `doc-deps-policy` |
| `ops-` | a change to a live system | `ops-rollout` |
| `pln-` | a list or a plan | `pln-triage` |
| `tmp-` | nothing worth naming; `ct` names these | `tmp-1112-1423` |
| `etc-` | anything else | `etc-dotfiles` |

The prefixes are a convention: `cl` takes any name. `clw`, `clr`, `cli` and `clp` apply `wrk-` and `rvw-` themselves. Tab completion on `cl ask-` lists one kind of session, and so does typing the prefix in the bare `cl` picker.

```sh
cl wrk-2108 implement the live items endpoint from the ENG-2108 spec
cl -d ~/work/gemyn wrk-py-pin pin the python 3.14 patch version
cl -w wrk-py-pin     # same, but in a new window instead of this one
cl 2108              # later: switch to wrk-2108's window, or resume it if the window is gone
cl 2108 run the tests  # same, and send that as the next message
cl -n 2108           # start over: a fresh session named wrk-2108, which cl 2108 resumes from now on
cl                   # pick a known session with fzf, most recent first
cl -l                # list known sessions; * marks ones with an open window
clw 2108             # cl wrk-2108 "what are the next steps for eng-2108?" (clw -n starts fresh)
clr 2108             # cl -n rvw-2108 "review prs open for eng-2108; don't run checks" (clr -r resumes)
cli                  # pick an open Linear issue assigned to you with fzf, then clw -n it (bare clw does the same)
ct what does jq's @tsv do with nulls?  # scratch session named tmp-<MMDD>-<HHMM>, no name needed
clp                  # pick an open GitHub PR waiting on your review or opened by you with fzf, then review it and its ticket's other open PRs fresh (bare clr does the same)
clw                  # in the picker, tab marks several issues: the first opens here, each of the others in a new window (clr, cli and clp too)
```

What happens on `cl <name> [prompt]`:

1. A window named `<name>` is already open in this tmux session: switch to it, and type the prompt into it if there is one. This avoids resuming one transcript in two terminals, which interleaves both into one history.
2. `<name>` has been used before: rename this window to `<name>` and run `claude --resume <name> [prompt]` from the directory the session started in. A `-d` given here is ignored with a note.
3. Otherwise: rename this window to `<name>`, run `claude --name <name> --session-id <uuid> [prompt]` from `-d DIR` (default: the current directory), and record the session.

`-n` skips steps 1 and 2 and starts a fresh session under the same name, in the directory the old one used unless `-d` says otherwise. The new session replaces the old one in the ledger, so `cl <name>` resumes the newest. Each new session gets its UUID up front and is resumed by it, which is what lets a name be reused without `claude --resume` having to guess between two sessions called `wrk-2108`.

Renaming a window turns off tmux's `automatic-rename` for it, so the title stays stable even though Claude rewrites the terminal title on every turn; `cl` turns it back on when `claude` exits. With `-w`, steps 2 and 3 open a new window named `<name>` instead, which has the same stable-title property. Outside tmux, `cl` just runs `claude` in the current terminal.

`clw` and `clr` ([`zsh/func/clw`](zsh/func/clw), [`zsh/func/clr`](zsh/func/clr)) are small wrappers that fix the prompt and the session name for a ticket; copy one to add another. Each names its session after the kind of work and the ticket number, `wrk-2108` for `clw` and `rvw-2108` for `clr`, so a ticket's work and review sessions sit side by side as separate windows and ledger entries, and a review never replaces the work session. Both take the ticket as `2108`, `eng-2108`, or either session name; any other name is used as it is. The prompt names the ticket as `eng-2108`; `CL_TICKET_PREFIX` changes the `eng`. `clw` resumes the ticket's work session, since the next steps build on what came before, and `clw -n` starts fresh. `clr` starts a fresh session every time, since a rerun after changes should not carry the last review's conclusions, and `clr -r` resumes. Plain `cl 2108` opens the same session as `clw 2108`, without the prompt. Every `clw`, `clr` and `clp` prompt also ends with `whenever you finish a review or open or update a pr, list the urls of the related prs`, so the links are in the session when a review finishes or a pull request changes; the prompts quoted here leave that sentence off.

`cli` and `clp` ([`zsh/func/cli`](zsh/func/cli), [`zsh/func/clp`](zsh/func/clp)) pick the ticket for you. `cli` lists the open Linear issues assigned to you on the `CL_TICKET_PREFIX` team through the [`linear`](https://github.com/schpet/linear-cli) CLI, with the issue rendered in the preview; choosing one runs `clw` on it. `clp` lists the open GitHub pull requests waiting on your review and the ones you opened, newest update first, through `gh search prs`, with `gh pr view` in the preview; choosing one opens a session named after the ticket in the branch name or title (`rvw-2108` for `eng-2108`), or `rvw-<repo>-<number>` when there is none, started in the repo's checkout from `$WORK_REPOS` when one matches, with the prompt `review <url> and any other prs open for eng-2108; don't run checks`, or `review <url>; don't run checks` when there is no ticket. In both, typing filters the list and `ctrl-a` toggles between your items and every open issue on the team or every open pull request in your organizations, keeping the filter; `-a` starts on the wide list. Both start a fresh session for the pick and take `-r` to resume the existing one instead, plus `-w` and `-d` like `clw` and `clr`. `clw` or `clr` with no ticket runs the matching picker, the way bare `cl` picks a known session, and passes `-a`, `-r`, `-w` and `-d` on to it.

In tmux, either picker takes several items: `tab` marks each one and `enter` opens them all, while `enter` with nothing marked opens the row under the cursor. The first one marked opens the way a single pick does, in the current window unless `-w` is given, and each of the others opens in a new window, as `-w` would; the first keeps the focus. Marks survive `ctrl-a` for rows that are in both lists. In `clp`, pull requests marked on the same ticket share one session, since the prompt already asks for the ticket's other open pull requests. Outside tmux there are no windows to open, so the pickers take one item.

`ct` ([`zsh/func/ct`](zsh/func/ct)) is for a session not worth naming. It makes up the name, `tmp-<MMDD>-<HHMM>` from the current time, and every word after it is the prompt. The session starts in the current directory, or `-d DIR`, and is recorded in the ledger like any other, so `cl tmp-<tab>` finds it again. A second `ct` in the same minute gets `-2` on the end.

All of these run `claude` in the current window, renamed to the slug for the life of the session and back to automatic naming afterwards. `-w` opens a new window named after the slug instead.

`cr` ([`zsh/func/cr`](zsh/func/cr)) is `claude --resume` with the same window naming: it opens Claude's own session picker, or resumes `cr <name>`, and the window takes the session's name once you have chosen, then goes back to automatic naming when `claude` exits. The session isn't known until you pick, so the rename comes from the `SessionStart` hook: `cr` sets `CLAUDE_ATTN_FOLLOW`, and [`zsh/bin/claude-attn`](zsh/bin/claude-attn) reads the name from Claude Code's registry of running sessions. It follows `/resume` and `/rename` inside that session too. A session that was never named leaves the window's name alone.

To jump between running sessions, `prefix C-c` opens an fzf popup listing every Claude Code process in tmux, started by `cl` or not, with its name, directory, and whether it is busy, and a preview of its pane below the list. The popup is sized to fit: the list plus a preview half the height of the terminal. Choosing one switches to that pane, across tmux sessions too. The list comes from the registry Claude Code keeps at `~/.claude/sessions/`, one JSON file per running process, via [`zsh/bin/claude-pick`](zsh/bin/claude-pick).

`cheatsheet` ([`zsh/bin/cheatsheet`](zsh/bin/cheatsheet)) prints all of this, plus the tmux keys, as a paged reference in the terminal.

Known sessions live in a tab-separated ledger at `~/.local/state/cl/sessions` (name, directory, created, session id). Tab completion reads it, so neither completion nor reopening depends on the format of Claude's transcript files. Delete a line to forget a session. Lines from before the id column was added resume by name.

## Prerequisites

1. Install [Homebrew](https://brew.sh)
2. `brew bundle` to install everything from the [Brewfile](Brewfile)
3. Set zsh as your default shell:
   ```
   sudo sh -c 'echo /usr/local/bin/zsh >> /etc/shells'
   chsh -s /usr/local/bin/zsh
   ```

## Setup

```
./setup
```

This script:
- Initializes all git submodules (ZSH plugins and Catppuccin themes)
- Symlinks tool configs (`bat`, `btop`, `ghostty`, `nvim`, `starship.toml`, etc.) into `~/.config/`
- Symlinks shell dotfiles (`zshrc`, `gitconfig`, `tmux.conf`, etc.) into `~/` with a `.` prefix
- Links Catppuccin theme files from submodules into each tool's config directory
- Sets up lazygit and k9s configs in `~/Library/Application Support/`

> **Warning:** This script `rm -rf`s existing files and directories at each target path before creating symlinks. If you have a real `~/.config/nvim` directory (or any other config), it will be **permanently deleted**, not just overwritten. Back up anything you want to keep before running this. Read through the [`setup`](setup) script to see exactly which paths are affected.

## Updating

```
./update
```

This script:
- Pulls the latest ZSH plugins and Catppuccin theme submodules
- Re-applies any changed theme configurations (lazygit, starship, bat cache)
- Runs `git pull` to fetch upstream dotfile changes

After it finishes, review the changes with `git diff` and commit anything you want to keep.

To update Neovim plugins separately, open Neovim and run `:Lazy` to open the lazy.nvim plugin manager.

## Customization

If you want to add your own settings without modifying tracked files, both zsh and tmux support `.local` overrides that are sourced automatically:

- **`~/.zshrc.local`** -- sourced at the end of `zshrc`. Add your own aliases, environment variables, or PATH entries here.
- **`~/.tmux.conf.local`** -- sourced at the end of `tmux.conf`. Override keybindings, status bar settings, etc.

These files are not tracked by git, so they'll survive updates and won't show up as changes in the repo.

## Gotchas

A few things that might trip you up if you're used to defaults:

- **tmux prefix is `C-y`** (not the default `C-b`). There's also a secondary prefix bound to `C-space`. See [`tmux.conf`](tmux.conf).
- **`;` and `:` are swapped in Neovim**, so you tap `;` to enter command mode. See [`nvim/lua/core/keymaps.lua`](nvim/lua/core/keymaps.lua).
- **The `g` alias disables zsh globbing** via `noglob`, so wildcards (`*`, `?`) in git commands are passed through literally instead of being expanded by the shell.

## Credits

The ZSH configuration draws heavily from [prezto](https://github.com/sorin-ionescu/prezto).
