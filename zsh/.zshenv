# Stow links this file from the checkout, which may live anywhere.
export DOTFILES=${DOTFILES:-${${(%):-%N}:A:h:h}}

export EDITOR=nvim
export BROWSER="chrome"

export PATH="/usr/local/bin:/usr/local/sbin:/usr/local/mysql/bin:$HOME/bin:$HOME/scripts:/opt/local/sbin:$PATH"
typeset -U path
path=("$HOME/.local/bin" "$HOME/.local/share/bob/nvim-bin" "$DOTFILES/bin" $path)

export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
export FZF_COMPLETION_TRIGGER=',,'
export RSPEC_CORES=6
export FILTHY_SHOW_EXIT_CODE=1

export NODE_OPTIONS="--max-old-space-size=16384"

export WORK_DIR="$HOME/Development"

[[ -f ~/.zshenv.local ]] && source ~/.zshenv.local
