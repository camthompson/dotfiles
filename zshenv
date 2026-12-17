if [[ "$OSTYPE" == darwin* ]]; then
  export BROWSER='open'
fi

export EDITOR='nvim'
export VISUAL='nvim'
export PAGER='less'
export MANPAGER='nvim +Man!'
export LESS='-F -g -i -M -R -S -w -X -z-4'

if [[ -z "$LANG" ]]; then
  eval "$(locale)"
fi

typeset -gU fpath path

fpath=(
  $HOME/.zsh/bundle/completions/src
  $HOME/.zsh/func
  $fpath
)

path=(
  $HOME/bin
  $HOME/.zsh/bin
  /Applications/MacVim.app/Contents/bin
  /opt/homebrew/bin/
  /usr/local/{bin,sbin}
  /usr/{bin,sbin}
  /{bin,sbin}
  $path
)

# Not for Claude Code: a mistyped or missing relative path would silently land
# in another checkout.
if [[ -z "$CLAUDECODE" ]]; then
  cdpath=(
    $HOME
    $HOME/src
    $HOME/work
  )
fi

export GLOW_STYLE="$HOME/.config/glow/catppuccin-mocha.json"

[[ -s $HOME/.zshenv.local ]] && source $HOME/.zshenv.local
