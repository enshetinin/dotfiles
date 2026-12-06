# Add deno completions to search path
if [[ ":$FPATH:" != *":/Users/yev/.zsh/completions:"* ]]; then export FPATH="/Users/yev/.zsh/completions:$FPATH"; fi
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

eval "$(/opt/homebrew/bin/brew shellenv)"

# Set directory where we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone --depth=1 git@github.com:zdharma-continuum/zinit.git ~/.local/share/zinit/zinit.git
fi

# Source/Load zinit
if [ -f "${ZINIT_HOME}/zinit.zsh" ]; then
  source "${ZINIT_HOME}/zinit.zsh"
fi

# Add in Powerlevel10k
zinit ice depth=1; zinit light romkatv/powerlevel10k

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light Aloxaf/fzf-tab

# Load zsh-completions
autoload -U compinit && compinit

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# --- Graphite ------------------------------------------------------------
# Every CLI uses ANSI indices, so ghostty's graphite-dark / graphite-light
# palette drives them all (0 surface, 8 muted, 7 secondary text, 4 accent).
# Comments in the command line: muted instead of the default bold black
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
# fzf (Ctrl-T, Alt-C, fzf-tab): accent for focus, greys for everything else
export FZF_DEFAULT_OPTS="--color=fg:-1,bg:-1,hl:4,fg+:15,bg+:0,hl+:4:bold,gutter:-1 \
--color=query:-1,prompt:4,pointer:4,marker:2,spinner:8,info:8,header:8,label:8 \
--color=border:0,separator:0,scrollbar:0 \
--prompt='› ' --pointer='▌' --marker='▌' --separator='─' --scrollbar='│'"
zstyle ':fzf-tab:*' use-fzf-default-opts yes
# bat follows the terminal palette instead of its own theme
export BAT_THEME="ansi"
# eza: names keep their color, metadata (permissions, dates, units) steps back
export EZA_COLORS="ur=90:uw=90:ux=90:ue=90:gr=90:gw=90:gx=90:tr=90:tw=90:tx=90:su=90:sf=90:xa=90:sn=37:sb=90:uu=37:gu=37:da=90:xx=90"

alias gh="cd ~/Desktop/"
alias gc="cd ~/.config/"
alias ..="cd .."
alias l="eza -l --icons"
alias show="ls -la --color=always"
alias gg="serie"
alias lg="lazygit"

# Understending app
alias qq="~/Desktop/personal/understanding/start.sh --open"

export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"

# Created by `pipx` on 2025-08-13 10:27:21
export PATH="$PATH:/Users/yev/.local/bin"
export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"


. "$HOME/.atuin/bin/env"

eval "$(atuin init zsh)"

alias love="/Applications/love.app/Contents/MacOS/love"

[[ -f ~/.config/broot/launcher/bash/br ]] && source ~/.config/broot/launcher/bash/br

eval "$(fzf --zsh)"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# pnpm
export PNPM_HOME="/Users/yev/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end


export PATH="$PATH:$HOME/development/flutter/bin"

alias luamake="'/Users/yev/.local/share/nvim/debuggers/luamake/luamake'"
. "/Users/yev/.deno/env"

export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"

alias blender='/Applications/Blender.app/Contents/MacOS/Blender'

# Unity CLI
. "/Users/yev/.unity/env"

# Disable dotnet telemetry
export DOTNET_CLI_TELEMETRY_OPTOUT=1
# dotnet global tools (csharpier, dotnet-ef...): /etc/paths.d adds
# "~/.dotnet/tools" with a literal ~ that zsh doesn't expand
export PATH="$PATH:$HOME/.dotnet/tools"
