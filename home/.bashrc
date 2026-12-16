export PATH="$PATH:/snap/bin"

# Load bash-completion first
if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
fi

# Then kubectl completion
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
# The folder pill shows how the last command went: blue fine, pink failed, yellow
# cancelled. theme-apply writes a starship config for each.
prompt_colour() {
  case $STARSHIP_CMD_STATUS in
    0) export STARSHIP_CONFIG=$HOME/.local/state/theme/starship/fine.toml ;;
    130) export STARSHIP_CONFIG=$HOME/.local/state/theme/starship/cancelled.toml ;;
    *) export STARSHIP_CONFIG=$HOME/.local/state/theme/starship/failed.toml ;;
  esac
}
starship_precmd_user_func=prompt_colour
eval "$(starship init bash)"

[ -f ~/.localrc ] && source ~/.localrc
[ -d /opt/homebrew/bin ] && export PATH=$PATH:/opt/homebrew/bin

alias ls='eza'
alias ks='eza'
alias ll='eza -al'
alias la='eza -a'
alias l='eza'
alias rc='source ~/.bashrc'
alias gituntrack='git update-index --skip-worktree'
alias gittrack='git update-index --no-skip-worktree'
alias listuntracked='git ls-files -v . | grep ^S'
alias grep='grep --color=always'
alias vi='nvim'
alias vim='nvim'
alias ci='vi'
alias off='sudo shutdown -h now'
alias python=python3
alias screenseconds="xset dpms "
alias untrack="git update-index --assume-unchanged"
alias track="git update-index --no-assume-unchanged"
alias ai="gh-copilot suggest"
alias gsr="git branch -a | grep "
alias s=". ~/.local/bin/set-sensitive-vars.sh"
#alias grxc="git restore --staged  modules/configuration/config/config.xml modules/configuration/config/database-config.xml studio/plugins/ij-studio/lib/studio-branding.jar  modules/configuration/config/plugin/registry/IBillingSummaryPlugin.gwp modules/configuration/config/plugin/registry/IBillingSystemPlugin.gwp"
alias grxc="git restore --staged  modules/configuration/config/config.xml modules/configuration/config/database-config.xml studio/plugins/ij-studio/lib/studio-branding.jar"
# git reset $(git merge-base origin/feature/PASO $(git branch --show-current))
alias ssh1p='ssh.exe'
alias c='claude'

export EDITOR=nvim
# VS Code stops to ask about WSL otherwise, which never opens from a launcher
export DONT_PROMPT_WSL_INSTALL=1

# Avoid duplicate Backspace deletion from enhanced keyboard events in Codex.
export CODEX_TUI_DISABLE_KEYBOARD_ENHANCEMENT=1

HISTSIZE=3000
HISTFILESIZE=4000
HISTTIMEFORMAT="%F %T "

function reset-lfs() {
    git rm --cached -r .
    git reset --hard
    git rm .gitattributes
    git reset .
    git checkout .
}

folder-size() {
  # Use the current directory if no directory is provided
  target_dir="${1:-.}"

  # Use du to calculate the size of each folder, then sort them in descending order
  du -sh "$target_dir"/* 2>/dev/null | sort -rh
}


export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
export PATH="$PATH:/opt/nvim-linux-x86_64/bin"
export PATH="$PATH:$HOME/.local/bin"
theme_state=$HOME/.local/state/theme
export EZA_CONFIG_DIR="$theme_state/eza"
export LG_CONFIG_FILE="$theme_state/lazygit/config.yml"
export BAT_THEME=Current
export FZF_DEFAULT_OPTS_FILE="$theme_state/fzf/colors"
# Fuzzy Ctrl+R only. Blank commands switch off its other two keys.
if [[ $- == *i* ]]; then
  FZF_CTRL_T_COMMAND="" FZF_ALT_C_COMMAND="" eval "$(fzf --bash)"
fi

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
alias sdkman='source "$HOME/.sdkman/bin/sdkman-init.sh"'
####################
# Added by sway-wsl2
####################

# Set environment variables when running sway
if [[ $XDG_SESSION_DESKTOP == "sway" ]]; then
  # Default browser is "wslview"
  export BROWSER=firefox

  # Allows xdg-open to open programs within the VM, instead of windows
  export DE=generic

  # Allow VSCode to open within the VM instead of telling you to install it on windows
  export DONT_PROMPT_WSL_INSTALL=1

  # Uncomment to get kitty working. GTK_USE_PORTAL may break some other things so I left it disabled for now
  # Kitty is low resolution in WSL2 though for some reason? Would stick to xfce4-terminal or another terminal emulator
  # export GTK_USE_PORTAL=1
  # export LIBGL_ALWAYS_INDIRECT=0
  # export GALLIUM_DRIVER=llvmpipe
fi

export CNI_PATH=~/.local/libexec/cni
export CNI_PATH=~/.local/libexec/cni
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
eval "$(~/.local/bin/mise activate bash)"

# Rust toolchain (rustup), if installed
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
export PATH=$PATH:$HOME/.maestro/bin

# A hello in each new terminal, when there is room for it.
if [[ $- == *i* ]] && [ "$(tput cols)" -ge 80 ]; then
  fastfetch -c "$theme_state/fastfetch/config.jsonc"
fi

. "$HOME/.local/bin/env"

# Terragrunt provider cache server: each provider version is downloaded once and
# symlinked into every unit (same mechanism CI uses in ins-internal-services-iac).
export TG_PROVIDER_CACHE=1
export TG_PROVIDER_CACHE_DIR="$HOME/.cache/terragrunt/providers"


# Added by Antigravity CLI installer
export PATH="/home/nixos/.local/bin:$PATH"
