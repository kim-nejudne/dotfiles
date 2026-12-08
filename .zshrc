# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
export PATH="$PATH:$HOME/.yarn/bin"
export EDITOR="nvim"
# export GTK_THEME="Arc-Dark"
export DROPLET="root@***REMOVED***"
export DEPLOY_HOST="root@***REMOVED***"

# Add ~/.local/bin to PATH if it exists
if [ -d "$HOME/.local/bin" ]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

if [ -e "$HOME/.local/bin" ]; then
  source "$HOME/.local/bin"
fi

if [ -e /usr/bin/volta ]; then
  export PATH="$HOME/.volta/bin:$PATH"
fi

if [ -e "$HOME/.volta/bin/bash-language-server" ]; then
  export PATH="$HOME/.volta/bin/bash-language-server:$PATH"
fi

if [ -d "$HOME/.cargo/bin" ]; then
  export PATH="$HOME/.cargo/bin:$PATH"
fi

if [ -d "$HOME/Documents/my-scripts" ]; then
  export PATH="$HOME/Documents/my-scripts:$PATH"
fi

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="robbyrussell"
ZSH_THEME="bira"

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

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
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
plugins=(git zsh-autosuggestions colorize colored-man-pages zsh-syntax-highlighting history)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Secrets (API keys, tokens) live outside git, one file per machine.
# Template: ~/Documents/dotfiles/secrets.zsh.example
[[ -r "$HOME/.config/zsh/secrets.zsh" ]] && source "$HOME/.config/zsh/secrets.zsh"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# pacman/yay stuff
# alias i="sudo pacman -S"
# alias q="sudo pacman -Ss"
# alias u="sudo pacman -R"
# alias update="yay -Syu"
alias cleanup='sudo pacman -Rns $(pacman -Qtdq)'
# alias yi="yay -S"
# alias yq="yay -Ss"

# Shortcuts
alias vim="nvim"
alias zshrc="nvim $HOME/.zshrc; source $HOME/.zshrc"
alias vimrc="vim $HOME/.vimrc"
alias nvimrc="cd $HOME/.config/nvim/"
alias config="cd $HOME/.config"
alias dotfiles="cd $HOME/Documents/dotfiles"
alias journal="cd $HOME/Documents/personal-notes/JOURNAL"
alias i3conf="cd $HOME/.config/i3"
alias learn="cd $HOME/Documents/learn"

# work shortcuts
alias ***REMOVED***="cd $HOME/Documents/***REMOVED***"
alias ***REMOVED***="cd $HOME/Documents/***REMOVED***/***REMOVED***-react"
alias reactui="cd $HOME/Documents/***REMOVED***/reactui"
alias tier1="cd $HOME/Documents/***REMOVED***/tier1-fl"
alias api-packages="cd $HOME/Documents/***REMOVED***/api-packages"
alias react-packages="cd $HOME/Documents/***REMOVED***/react-packages"
alias vendor="yarn ***REMOVED***-react-scripts vendor"
alias mono="cd $HOME/Documents/work/***REMOVED***/***REMOVED***-mono/"
alias api="cd $HOME/Documents/work/***REMOVED***/***REMOVED***-api/"
alias poke="cd $HOME/Documents/personal-projects/poke-project/"

# CLI tool aliases
# alias ls="exa"
# alias ll="exa -lg"
# alias lt="exa -T -L 2"
# alias llt="exa -lgT -L 2"
# alias cat="bat --theme TwoDark"

alias tarot="evince $HOME/Downloads/rainymoons_tarot.pdf"
alias cups="firefox http://localhost:631"
alias watch="yarn turbo watch dev --filter @***REMOVED***-group/proposals"
alias prop="yarn turbo dev --filter @***REMOVED***-group/proposals"
alias proj="yarn turbo dev --filter @***REMOVED***-group/projects"
alias sca="yarn turbo dev --filter @***REMOVED***-group/scaffold"
alias ***REMOVED***="cd $HOME/Documents/work/***REMOVED***/"
alias main="cd $HOME/Documents/work/***REMOVED***/***REMOVED***-main"
alias admin="cd $HOME/Documents/work/***REMOVED***/***REMOVED***-adminpanel-main"
alias ***REMOVED***="cd $HOME/Documents/work/***REMOVED***/"
alias vpu="cd $HOME/Documents/work/***REMOVED***-***REMOVED***-***REMOVED***/"
alias portfolio="cd $HOME/Documents/personal-projects/portfolio/"
alias projects="cd $HOME/Documents/personal-projects/"
alias droplet="ssh root@***REMOVED***"
alias penguin-gym="cargo run --release --manifest-path $HOME/Projects/penguin-gym/Cargo.toml --"

# set default microphone
# pactl set-default-source 'alsa_input.pci-0000_2d_00.4.analog-stereo'
# alias fixmonitor="/usr/local/bin/setup-monitors.sh"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# surfshark wireguard tunnels (configs in /etc/wireguard/)
vpn() {
  local active
  case "$1" in
    up)
      active="$(sudo wg show interfaces)"
      [[ -n "$active" ]] && { echo "already up: $active"; return 1; }
      sudo wg-quick up "${2:-us-sfo}"
      ;;
    down)
      active="$(sudo wg show interfaces)"
      [[ -z "$active" ]] && { echo "no tunnel is up"; return 1; }
      sudo wg-quick down "$active"
      ;;
    status)
      active="$(sudo wg show interfaces)"
      if [[ -z "$active" ]]; then echo "no tunnel is up"; else sudo wg show; fi
      curl -s --max-time 10 https://ipinfo.io/json
      ;;
    list)
      sudo find /etc/wireguard -maxdepth 1 -name '*.conf' -printf '%f\n' | sed 's/\.conf$//'
      ;;
    *)
      echo "usage: vpn {up [server]|down|status|list}"
      ;;
  esac
}

# Skip PROMPT_SP (the reverse-video "%" marking output that didn't end in a
# newline) for the first prompt only. Under Hyprland a new terminal can be
# re-tiled narrower while zsh draws its first prompt; the marker's padding then
# wraps and leaves a stray "%" at the top-left. Nothing can be unterminated
# before the first prompt, so later prompts keep the marker.
unsetopt PROMPT_SP
autoload -Uz add-zsh-hook
_prompt_sp_after_first_prompt() {
  setopt PROMPT_SP
  add-zsh-hook -d precmd _prompt_sp_after_first_prompt
}
add-zsh-hook precmd _prompt_sp_after_first_prompt

