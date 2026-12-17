# zmodload zsh/zprof

if [ -f '/etc/zprofile' ]; then
  echo "/etc/zprofile is back. Delete it to keep it from trolling you."
fi

setopt NO_BEEP            # Shut up.
setopt BRACE_CCL          # Allow brace character class list expansion.
setopt RC_QUOTES          # Allow 'Henry''s Garage' instead of 'Henry'\''s Garage'.
setopt LONG_LIST_JOBS     # List jobs in the long format by default.
setopt AUTO_RESUME        # Attempt to resume existing job before creating a new process.
setopt NOTIFY             # Report status of background jobs immediately.
unsetopt BG_NICE          # Don't run all background jobs at a lower priority.
unsetopt HUP              # Don't kill jobs on shell exit.
unsetopt CHECK_JOBS       # Don't report on jobs when shell exit.
setopt EXTENDED_GLOB      # This is necessary for a lot of stuff.
setopt NO_CASE_GLOB       # Glob without case sensitivity.
setopt MULTIOS            # Write to multiple descriptors.
unsetopt CLOBBER          # Do not overwrite existing files with > and >>.
                          # Use >! and >>! to bypass.

# Disable flow control
stty stop undef
stty start undef

# Aliases {{{
alias g='noglob mygit'
alias k='kubectl'

alias c=cd
for index ({1..9}) alias "$index"="cd +${index}"; unset index
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

alias v='nvim'
alias vd='v -d'
alias vw='v -R'

alias rm='rm -i'
alias mkdir='mkdir -p'
alias md='mkdir'
alias mv='mv -i'
alias cp='cp -i'
alias d='dirs -v'
alias f=fg
alias bc='bc -q'
alias ip='curl www.icanhazip.com'

alias duh='du -ch'

# Disable globbing.
alias jq='noglob jq'
alias fc='noglob fc'
alias find='noglob find'
alias history='noglob history'
alias locate='noglob locate'
alias rsync='noglob rsync'
alias scp='noglob scp'
alias sftp='noglob sftp'

alias l='eza --git --icons'
alias la='eza --git --icons -a'
alias ll='eza --git --icons -l'
alias lal='eza --git --icons -al'
lt() {
  local level="" dir=""
  for arg in "$@"; do
    if [[ "$arg" =~ ^[0-9]+$ ]]; then
      level="$arg"
    else
      dir="$arg"
    fi
  done
  eza --git --icons --tree ${level:+--level="$level"} ${dir:+"$dir"}
}
lta() {
  local level="" dir=""
  for arg in "$@"; do
    if [[ "$arg" =~ ^[0-9]+$ ]]; then
      level="$arg"
    else
      dir="$arg"
    fi
  done
  eza --git --icons --tree -a ${level:+--level="$level"} ${dir:+"$dir"}
}
ltd() {
  local level="" dir=""
  for arg in "$@"; do
    if [[ "$arg" =~ ^[0-9]+$ ]]; then
      level="$arg"
    else
      dir="$arg"
    fi
  done
  eza --git --icons --tree --only-dirs ${level:+--level="$level"} ${dir:+"$dir"}
}
# }}}

# Colors {{{
export ACK_COLOR_MATCH='red'

export LESS_TERMCAP_mb=$'\E[01;31m'      # Begins blinking.
export LESS_TERMCAP_md=$'\E[0;36m'       # Begins bold.
export LESS_TERMCAP_me=$'\E[0m'          # Ends mode.
export LESS_TERMCAP_se=$'\E[0m'          # Ends standout-mode.
export LESS_TERMCAP_so=$'\E[0;30;44m'    # Begins standout-mode.
export LESS_TERMCAP_ue=$'\E[0m'          # Ends underline.
export LESS_TERMCAP_us=$'\E[0;32m'       # Begins underline.

if which dircolors > /dev/null; then
  # GNU Core Utilities
  alias ls='ls --group-directories-first'

  if [[ -s "$HOME/.dir_colors" ]]; then
    eval "$(dircolors "$HOME/.dir_colors")"
  else
    eval "$(dircolors)"
  fi

  alias ls="$aliases[ls] --color=auto"
else
  # BSD Core Utilities
  # Define colors for BSD ls.
  export LSCOLORS='exfxcxdxbxGxDxabagacad'

  # Define colors for the completion system.
  export LS_COLORS='di=34:ln=35:so=32:pi=33:ex=31:bd=36;01:cd=33;01:su=31;40;07:sg=36;40;07:tw=32;40;07:ow=33;40;07:'
fi
# }}}

# Completion {{{
autoload -Uz compinit && compinit -i

# kubectl completions
if command -v kubectl &> /dev/null; then
  source <(kubectl completion zsh)
fi

setopt COMPLETE_IN_WORD    # Complete from both ends of a word.
setopt ALWAYS_TO_END       # Move cursor to the end of a completed word.
setopt PATH_DIRS           # Perform path search even on command names with slashes.
setopt AUTO_MENU           # Show completion menu on a succesive tab press.
setopt AUTO_LIST           # Automatically list choices on ambiguous completion.
setopt AUTO_PARAM_SLASH    # If completed parameter is a directory, add a trailing slash.
setopt MENU_COMPLETE       # Autoselect the first completion entry.
unsetopt FLOW_CONTROL      # Disable start/stop characters in shell editor.

# Treat these characters as part of a word.
export WORDCHARS='*?_-.[]~&;!#$%^(){}<>'

# Case-insensitive (all), partial-word, and then substring completion.
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# Group matches and describe.
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*:matches' group 'yes'
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*:options' auto-description '%d'
zstyle ':completion:*:corrections' format ' %F{green}-- %d (errors: %e) --%f'
zstyle ':completion:*:descriptions' format ' %F{yellow}-- %d --%f'
zstyle ':completion:*:messages' format ' %F{purple} -- %d --%f'
zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'
zstyle ':completion:*:default' list-prompt '%S%M matches%s'
zstyle ':completion:*' format ' %F{yellow}-- %d --%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes

# Fuzzy match mistyped completions.
zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric

# Increase the number of errors based on the length of the typed word.
zstyle -e ':completion:*:approximate:*' max-errors 'reply=($((($#PREFIX+$#SUFFIX)/3))numeric)'

# Don't complete unavailable commands.
zstyle ':completion:*:functions' ignored-patterns '(_*|pre(cmd|exec))'

# Array completion element sorting.
zstyle ':completion:*:*:-subscript-:*' tag-order indexes parameters

# Directories
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*:*:cd:*:directory-stack' menu yes select
zstyle ':completion:*:-tilde-:*' group-order 'named-directories' 'path-directories' 'users' 'expand'
zstyle ':completion:*' squeeze-slashes true

# History
zstyle ':completion:*:history-words' stop yes
zstyle ':completion:*:history-words' remove-all-dups yes
zstyle ':completion:*:history-words' list false
zstyle ':completion:*:history-words' menu yes

# Populate hostname completion.
zstyle -e ':completion:*:hosts' hosts 'reply=(
  ${=${${(f)"$(cat {/etc/ssh_,~/.ssh/known_}hosts(|2)(N) 2>/dev/null)"}%%[#| ]*}//,/ }
  ${=${(f)"$(cat /etc/hosts(|)(N) <<(ypcat hosts 2>/dev/null))"}%%\#*}
  ${=${${${${(@M)${(f)"$(cat ~/.ssh/config 2>/dev/null)"}:#Host *}#Host }:#*\**}:#*\?*}}
)'

# Ignore multiple entries.
zstyle ':completion:*:(rm|kill|diff):*' ignore-line other
zstyle ':completion:*:rm:*' file-patterns '*:all-files'

# Kill
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USER -o pid,user,comm -w'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;36=0=01'
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:*:kill:*' force-list always
zstyle ':completion:*:*:kill:*' insert-ids single

# Man
zstyle ':completion:*:manuals' separate-sections true
zstyle ':completion:*:manuals.(^1*)' insert-sections true

# SSH/SCP/RSYNC
zstyle ':completion:*:(scp|rsync):*' tag-order 'hosts:-host:host hosts:-domain:domain hosts:-ipaddr:ip\ address *'
zstyle ':completion:*:(scp|rsync):*' group-order users files all-files hosts-domain hosts-host hosts-ipaddr
zstyle ':completion:*:ssh:*' tag-order users 'hosts:-host:host hosts:-domain:domain hosts:-ipaddr:ip\ address *'
zstyle ':completion:*:ssh:*' group-order hosts-domain hosts-host users hosts-ipaddr
zstyle ':completion:*:(ssh|scp|rsync):*:hosts-host' ignored-patterns '*(.|:)*' loopback ip6-loopback localhost ip6-localhost broadcasthost
zstyle ':completion:*:(ssh|scp|rsync):*:hosts-domain' ignored-patterns '<->.<->.<->.<->' '^[-[:alnum:]]##(.[-[:alnum:]]##)##' '*@*'
zstyle ':completion:*:(ssh|scp|rsync):*:hosts-ipaddr' ignored-patterns '^(<->.<->.<->.<->|(|::)([[:xdigit:].]##:(#c,2))##(|%*))' '127.0.0.<->' '255.255.255.255' '::1' 'fe80::*'

# <cr> in menu selects and sends command
zmodload zsh/complist
bindkey -M menuselect '^M' .accept-line
# }}}

# Directories {{{
autoload -Uz zmv

setopt AUTO_CD              # Auto changes to a directory without typing cd.
setopt AUTO_PUSHD           # Push the old directory onto the stack on cd.
setopt PUSHD_IGNORE_DUPS    # Do not store duplicates in the stack.
setopt PUSHD_SILENT         # Do not print the directory stack after pushd or popd.
setopt PUSHD_TO_HOME        # Push to home directory when no argument is given.
setopt CDABLE_VARS          # Change directory to a path stored in a variable.
setopt AUTO_NAME_DIRS       # Auto add variable-stored paths to ~ list.
# }}}

# Editor {{{
zmodload zsh/terminfo

autoload -Uz url-quote-magic
zle -N self-insert url-quote-magic
autoload -Uz edit-command-line
zle -N edit-command-line

bindkey -v

export KEYTIMEOUT=1

source $HOME/.zsh/bundle/history-substring-search/zsh-history-substring-search.zsh
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=green,fg=#1e1e2e'

function editor-info {
  # Clean up previous $editor_info.
  unset editor_info
  typeset -gA editor_info

  if [[ "$KEYMAP" == 'vicmd' ]]; then
    zstyle -s ':keymap:command' format 'REPLY'
    editor_info[keymap]="$REPLY"
  else
    if [[ "$ZLE_STATE" == *overwrite* ]]; then
      zstyle -s ':keymap:overwrite' format 'REPLY'
      editor_info[keymap]="$REPLY"
    else
      zstyle -s ':keymap:insert' format 'REPLY'
      editor_info[keymap]="$REPLY"
    fi
  fi

  unset REPLY

  zle reset-prompt
  zle -R
}
zle -N editor-info

function __set_beam_cursor {
    echo -ne '\e[6 q'
}

function __set_block_cursor {
    echo -ne '\e[2 q'
}

builtin typeset -ag precmd_functions
precmd_functions+=(__set_beam_cursor)

# Label the tmux window with what the shell is doing, the way claude-attn does
# for Claude Code sessions: ▶ while a command runs, ▷ at the prompt, ✓ when a
# command finished while you were in another window. Programs in
# __attn_interactive wait on you, so they count as at the prompt. The
# "is done" message only shows for commands that ran at least ten seconds.
if [[ -n $TMUX_PANE ]]; then
  typeset -ga __attn_interactive=(vim vi view nvim less more man fzf ssh mosh
    lazygit k9s btop htop top glow bat tig)
  typeset -gi __attn_started=-1

  function __attn_preexec {
    __attn_started=$SECONDS
    # $2 is the command with aliases expanded; skip leading VAR=value and sudo
    # to find the program.
    local -a words=(${(z)2})
    while (( $#words > 1 )) && [[ $words[1] == (*=*|sudo) ]]; do
      shift words
    done
    if (( ${__attn_interactive[(Ie)${words[1]:t}]} )); then
      claude-attn -s start
    else
      claude-attn -s prompt
    fi
  }

  function __attn_precmd {
    if (( __attn_started < 0 )); then
      # No command ran: a fresh shell, or Ctrl-C at an empty prompt. stop
      # would mark a window you aren't looking at as done.
      claude-attn -s start
    elif (( SECONDS - __attn_started >= 10 )); then
      claude-attn -s stop
    else
      claude-attn -s -q stop
    fi
    __attn_started=-1
  }

  builtin typeset -ag preexec_functions
  preexec_functions+=(__attn_preexec)
  precmd_functions+=(__attn_precmd)
fi

function zle-keymap-select zle-line-init zle-line-finish {
  # The terminal must be in application mode when ZLE is active for $terminfo
  # values to be valid.
  if (( $+terminfo[smkx] && $+terminfo[rmkx] )); then
    case "$0" in
      (zle-line-init)
        # Enable terminal application mode.
        echoti smkx
      ;;
      (zle-line-finish)
        # Disable terminal application mode.
        echoti rmkx
      ;;
    esac
  fi

  # Update editor information.
  zle editor-info

  case $KEYMAP in
    vicmd) __set_block_cursor;;
    viins|main) __set_beam_cursor;;
  esac
}
zle -N zle-keymap-select
zle -N zle-line-finish
zle -N zle-line-init

# Toggles emacs overwrite mode and updates editor information.
function overwrite-mode {
  zle .overwrite-mode
  zle editor-info
}
zle -N overwrite-mode

# Enters vi insert mode and updates editor information.
function vi-insert {
  zle .vi-insert
  zle editor-info
}
zle -N vi-insert

# Moves to the first non-blank character then enters vi insert mode and updates
# editor information.
function vi-insert-bol {
  zle .vi-insert-bol
  zle editor-info
}
zle -N vi-insert-bol

# Enters vi replace mode and updates editor information.
function vi-replace  {
  zle .vi-replace
  zle editor-info
}
zle -N vi-replace

bindkey -M vicmd v edit-command-line
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^B' backward-char
bindkey -M viins '^D' delete-char-or-list
bindkey -M viins '^E' end-of-line
bindkey -M viins '^F' forward-char
bindkey -M viins '^K' kill-line
bindkey -M vicmd '?' history-incremental-search-backward
bindkey -M vicmd '/' history-incremental-search-forward
bindkey -M viins '^T' transpose-chars
bindkey -M viins '^Y' yank
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^[[3~' delete-char
bindkey -M vicmd 'u' undo
bindkey -M viins '^N' history-substring-search-down
bindkey -M viins '^P' history-substring-search-up
bindkey -M vicmd '^R' redo
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down
bindkey -M viins ' ' magic-space
bindkey '^[[Z' reverse-menu-complete
bindkey -M viins '^U' backward-kill-line

# Clear screen on empty enter
clear-on-empty() {
  if [[ -z $BUFFER ]]; then
    zle clear-screen
  else
    zle accept-line
  fi
}
zle -N clear-on-empty
bindkey '^M' clear-on-empty
# }}}

# Functions {{{
func_glob='^([_.]*|prompt_*_setup)(.N:t)'
for func ($HOME/.zsh/func/$~func_glob) autoload -Uz $func; unset func func_glob

function mygit {
  if [[ $# > 0  ]]; then
    git "$@"
  else
    git status --short --ignore-submodules
  fi
}
compdef mygit=git

function mcd {
  mkdir -p "$*" && cd "$*"
}

function workuv {
  GIT_SSH_COMMAND="ssh -i ~/.ssh/id_work" uv "$@"
}
# }}}

# History {{{
export HISTFILE="${ZDOTDIR:-$HOME}/.zhistory"       # The path to the history file.
export HISTSIZE=100000                   # The maximum number of events to save in the internal history.
export SAVEHIST=100000                   # The maximum number of events to save in the history file.

setopt BANG_HIST                 # Treat the '!' character specially during expansion.
setopt EXTENDED_HISTORY          # Write the history file in the ':start:elapsed;command' format.
setopt INC_APPEND_HISTORY        # Write to the history file immediately, not when the shell exits.
setopt SHARE_HISTORY             # Share history between all sessions.
setopt HIST_EXPIRE_DUPS_FIRST    # Expire a duplicate event first when trimming history.
setopt HIST_IGNORE_DUPS          # Do not record an event that was just recorded again.
setopt HIST_IGNORE_ALL_DUPS      # Delete an old recorded event if a new event is a duplicate.
setopt HIST_FIND_NO_DUPS         # Do not display a previously found event.
setopt HIST_IGNORE_SPACE         # Do not record an event starting with a space.
setopt HIST_SAVE_NO_DUPS         # Do not write a duplicate event to the history file.
setopt HIST_VERIFY               # Do not execute immediately upon history expansion.
setopt NO_HIST_BEEP              # Don't beep when accessing non-existent history.
# }}}

# AWS Access {{{
function aws-login() {
    unset AWS_ACCESS_KEY_ID
    unset AWS_SECRET_ACCESS_KEY
    unset AWS_SESSION_TOKEN

    if [ -z "$1" ]; then
        echo "This function requires an AWS profile name"
        return 1
    fi

    unset AWS_PROFILE
    export AWS_PROFILE=$1

    aws sts get-caller-identity &> /dev/null
    EXIT_CODE="$?"

    if [[ "$EXIT_CODE" == "0" ]]; then
        # echo "AWS Session is stil valid."
    else
        echo "AWS Session expired. Refreshing Session."
        aws sso login --profile $1
    fi
}
# }}}

# Fast syntax highlighting with Catppuccin theme. fast-theme persists its
# choice in ~/.cache/fsh and the plugin loads that on startup, so re-apply
# ours whenever the cache has drifted (it's a no-op otherwise).
source $HOME/.zsh/bundle/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
[[ "$FAST_THEME_NAME" == "catppuccin-mocha" ]] || fast-theme XDG:catppuccin-mocha &>/dev/null

# Source Catppuccin theme for fzf
[[ -f $HOME/.zsh/catppuccin-fzf.sh ]] && source $HOME/.zsh/catppuccin-fzf.sh

# Configure fzf to use fd and tmux popup
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --line-range :500 {}'"
export FZF_ALT_C_COMMAND="$HOME/.zsh/bin/fzf-cd-candidates"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons {}'"

# Use tmux popup if inside tmux
if [[ -n "$TMUX" ]]; then
  export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --tmux 90%,70% --reverse"
else
  export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS --reverse --height=70%"
fi

# Setup fzf key bindings and completion
source <(fzf --zsh)

# Atuin (shell history)
if command -v atuin &> /dev/null; then
  eval "$(atuin init zsh --disable-up-arrow)"
fi

# fzf aliases
z() {
  local dir query root
  root="$PWD"
  query=""

  if [[ -n "$1" ]]; then
    if [[ -d "$1" ]]; then
      root="$(cd "$1" && pwd)"
    else
      query="$1"
    fi
  fi

  dir=$(fd --type d --min-depth 1 --max-depth 2 . "$root" | sed "s|^${root}/||" | fzf ${query:+--query "$query"})
  [[ -n "$dir" ]] && cd "$root/$dir"
}
alias vp='nvim $(fzf --preview "bat --color=always {}")'
alias vh='nvim $(history | fzf | sed "s/.*vim //g")'
alias rgf='rg --files-with-matches --no-messages "" | fzf --preview "bat --color=always {}"'
alias rgp='rg . | fzf --delimiter ":" --preview "bat --color=always {1} --highlight-line {2}"'
alias pfk='ps aux | fzf | awk "{print \$2}" | xargs kill'
alias gfo='git branch | fzf | xargs git checkout'
alias gfs='git log --oneline | fzf --no-sort --preview "git show --color=always {1}" | awk "{print \$1}" | xargs git show'
alias ghpr='gh pr list --limit 100 | fzf --preview "gh pr view {1} --comments" --preview-window down:60% | awk "{print \$1}" | xargs gh pr view --web'
alias ghco='gh pr list --limit 100 | fzf --preview "gh pr view {1} --comments" --preview-window down:60% | awk "{print \$1}" | xargs gh pr checkout'
function ghd() {
    if [[ "$PWD" = "$HOME/work"* ]] && [[ -f "$HOME/work/.gh-dash.yml" ]]; then
        gh dash --config "$HOME/work/.gh-dash.yml" "$@"
    else
        gh dash "$@"
    fi
}

# yazi (cd to last directory on exit)
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# preview file (markdown via glow, images via chafa, code via bat)
# in tmux: opens in a floating popup. outside tmux: outputs directly.
function p() {
  if [[ -z "$1" ]]; then
    echo "Usage: p <file>"
    return 1
  fi

  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "File not found: $file"
    return 1
  fi

  local absfile="${file:A}"
  local cmd use_popup=true
  case "${file:e:l}" in
    md|markdown)  cmd="glow -p ${(q)absfile}" ;;
    png|jpg|jpeg|gif|webp|svg|bmp|ico|tiff)
      cmd="chafa ${(q)absfile}"
      use_popup=false
      ;;
    *)  cmd="bat --color=always --style=numbers ${(q)absfile}" ;;
  esac

  if [[ "$use_popup" == true ]] && [[ -n "$TMUX" ]]; then
    tmux popup -w 80% -h 80% -E "PATH=\"$PATH\" $cmd"
  else
    eval "$cmd"
  fi
}

alias oc='opencode'
alias occ='opencode --continue'
ocs() {
  local session
  session=$(opencode session list --format json | jq -r '.[] | "\(.id)\t\(.title)"' | fzf | cut -f1)
  [[ -n "$session" ]] && opencode --session "$session"
}

alias cc='claude --continue'
# cr is a function: ~/.zsh/func/cr

[[ -s $HOME/.zshrc.local ]] && source $HOME/.zshrc.local

# GitHub PR listing function
ghprs() {
  local since_date="${1:-$(date -v-2w +%Y-%m-%d)}"
  local repos=("$HOME/work/argocd" "$HOME/work/cloud" "$HOME/work/eda" "$HOME/work/gemyn")

  echo "Fetching PRs authored by you since $since_date..."
  echo ""

  for repo in "${repos[@]}"; do
    local repo_name=$(basename "$repo")

    if [[ -d "$repo" ]]; then
      local prs=$(cd "$repo" && gh pr list --author "@me" --search "created:>=$since_date" --state all --json number,title,state,createdAt,url --limit 100 2>/dev/null)

      if [[ -n "$prs" && "$prs" != "[]" ]]; then
        echo "## $repo_name"
        echo "$prs" | jq -r '.[] | "- #\(.number) - \(.title) (\(.state), \(.createdAt | split("T")[0]))"'
        echo ""
      fi
    else
      echo "Warning: Directory $repo does not exist" >&2
    fi
  done
}

alias kcd='kubectl config use-context docker-desktop'

# Prompt {{{
# autoload -Uz promptinit && promptinit
# prompt cam
eval "$(starship init zsh)"
# }}}

# mise (runtime version manager + direnv replacement)
if command -v mise &> /dev/null; then
  eval "$(mise activate zsh)"
fi

. "$HOME/.local/bin/env"

# Claude Code's Bash tool snapshots this shell. Give it bash-like globbing and
# drop the interactive guards, which hang or silently do nothing without a TTY.
# Must stay last so nothing above re-adds these.
if [[ -n "$CLAUDECODE" ]]; then
  setopt CLOBBER NO_NOMATCH
  unalias cp mv rm f g 2>/dev/null
fi
