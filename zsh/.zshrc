# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#   source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
# fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="${HOME}/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyshell/ohmyshell/wiki/Themes
# ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to automatically update without prompting.
# DISABLE_UPDATE_PROMPT="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS=true

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  nvm
  colored-man-pages
  # ssh-agent
  bgnotify
  rsync
  command-not-found
  zsh-interactive-cd
  zsh-autosuggestions
  zsh-syntax-highlighting
  #zsh-autocomplete
)

zstyle ':omz:plugins:nvm' lazy yes
#zstyle ':autocomplete:*' default-context history-incremental-search-backward
#zstyle ':autocomplete:history-incremental-search-backward:*' min-input 1


# If the above didn't help or you want to skip the verification of insecure directories
ZSH_DISABLE_COMPFIX="true"

source $ZSH/oh-my-zsh.sh
[[ -f "${HOME}/.fzf.zsh" ]] && source "${HOME}/.fzf.zsh"

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=es_AR.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Remove older command from the history if a duplicate is to be added.
setopt CORRECT
setopt HIST_IGNORE_ALL_DUPS
setopt NULL_GLOB
unsetopt PROMPT_SP

# Set what highlighters will be used.
# See https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/docs/highlighters.md
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyshell="mate ~/.oh-my-zsh"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
# [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
[[ -d "${HOME}/.automaticScripts" ]] && PATH=${PATH}${PATH:+:}${HOME}/.automaticScripts
[[ -d "${HOME}/.local/bin" ]] && PATH=${PATH}${PATH:+:}${HOME}/.local/bin
[[ -d "${HOME}/.local/sbin" ]] && PATH=${PATH}${PATH:+:}${HOME}/.local/sbin
[[ -d "${HOME}/bin" ]] && PATH=${PATH}${PATH:+:}${HOME}/bin
[[ -d "${HOME}/sbin" ]] && PATH=${PATH}${PATH:+:}${HOME}/sbin

export PATH

[[ -f "${HOME}/.myshell/mods/language.sh" ]] && source "${HOME}/.myshell/mods/language.sh"

_change_dir() {
  local dirtomove
  dirtomove=$(find . -maxdepth 1 -mindepth 1 -type d -printf '%f\n' 2>/dev/null | sort | fzf)
  if [[ -n "$dirtomove" ]]; then
    cd -- "$dirtomove"
  fi
}

_reverse_search() {
  local selected_command
  selected_command=$(fc -rnl 1 | fzf)
  if [[ -n "$selected_command" ]]; then
    LBUFFER="$selected_command"
  fi
}

zle -N _change_dir
bindkey '^h' _change_dir

zle -N _reverse_search
bindkey '^r' _reverse_search

# Allow alias expansion after sudo (safe with setopt CORRECT, no nocorrect aliases)
alias sudo='sudo '
if [[ -f /usr/bin/batcat ]]; then
  alias bat='batcat'
fi

# CUSTOM ALIASES
case "$CPUTYPE" in
arm|armv7*) echo "ARM detected, ignoring some configs" ;;
*) alias ls='lsd' ;;
esac

alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

alias rshell='cd ~/.myshell && git reset --hard && git pull && bash ~/.myshell/install.sh'
alias ushell='bash ~/.myshell/update.sh && omz update && omz reload'
alias pshell='cd ~/.myshell && git reset --hard && git pull && bash ~/.myshell/update.sh && omz update && omz reload'
alias publicip='dig +short myip.opendns.com @resolver1.opendns.com'

# find out which distribution we are running on
_distro=""
if [[ -r /etc/os-release ]]; then
  local _k _v
  while IFS='=' read -r _k _v; do
    if [[ "$_k" == "ID" ]]; then
      _distro="${${_v//\"/}:l}"
      break
    fi
  done < /etc/os-release
fi

# update alias
case $_distro in
*neon*) alias uos='sudo apt-mark auto $(apt-mark showmanual | grep -E "^linux-([[:alpha:]]+-)+[[:digit:].]+-[^-]+(|-.+)$"); sudo pkcon refresh && sudo pkcon -y update' ;;
*) alias uos='sudo apt-mark auto $(apt-mark showmanual | grep -E "^linux-([[:alpha:]]+-)+[[:digit:].]+-[^-]+(|-.+)$"); sudo apt update && sudo apt -y upgrade && sudo apt -y autoremove' ;;
esac

# set an icon based on the distro
case $_distro in
*kali*) ICON="ﴣ" ;;
*neon*) ICON="" ;;
*arch*) ICON="" ;;
*debian*) ICON="" ;;
*raspbian*) ICON="" ;;
*ubuntu*) ICON="" ;;
*elementary*) ICON="" ;;
*fedora*) ICON="" ;;
*coreos*) ICON="" ;;
*gentoo*) ICON="" ;;
*mageia*) ICON="" ;;
*centos*) ICON="" ;;
*opensuse* | *tumbleweed*) ICON="" ;;
*sabayon*) ICON="" ;;
*slackware*) ICON="" ;;
*linuxmint*) ICON="" ;;
*alpine*) ICON="" ;;
*aosc*) ICON="" ;;
*nixos*) ICON="" ;;
*devuan*) ICON="" ;;
*manjaro*) ICON="" ;;
*rhel*) ICON="" ;;
*) ICON="" ;;
esac

export STARSHIP_DISTRO="$ICON"

function set_win_title() {
  echo -ne "\033]0;$USER@$HOST: $(basename "$PWD")\007"
}
precmd_functions+=(set_win_title)

function free_space() {
  unset FREE_SPACE_RED FREE_SPACE_YELLOW FREE_SPACE_GREEN
  FREE_SPACE="$(df --output=pcent . | sed 1d | awk '{ print (substr($1, 1, length($1)-1)) }')"
  if [[ $FREE_SPACE -gt 95 ]]; then
    export FREE_SPACE_RED="$FREE_SPACE%"
  elif [[ $FREE_SPACE -gt 90 ]]; then
    export FREE_SPACE_YELLOW="$FREE_SPACE%"
  else
    export FREE_SPACE_GREEN="$FREE_SPACE%"
  fi
}
precmd_functions+=(free_space)

[[ -f "${HOME}/.myshell/mods/zshrc.sh" ]] && source "${HOME}/.myshell/mods/zshrc.sh"

eval "$(starship init zsh)"
