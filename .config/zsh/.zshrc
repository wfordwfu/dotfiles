
# Load Bootstrap functions

if [[ -r $ZDOTDIR/bootstrap.zsh ]]; then
  source $ZDOTDIR/bootstrap.zsh
else
  print -u2 "zshrc: bootstrap.zsh missing"
fi

# Aliases

if [[ $OSTYPE == darwin* ]]; then
  alias ls='ls -aFhG'
else
  alias ls='ls -aFh --color=auto'
fi

if (( $+commands[bat] )); then
  alias cat='bat'
elif (( $+commands[batcat] )); then
  alias cat='batcat'   # Debian and Ubuntu install bat under this name
fi

alias vim='nvim'
alias cp='cp -i'
alias mv='mv -i'
alias 000='perm 000'
alias 644='perm 644'
alias 755='perm 755'
alias 777='perm 777'
alias ..='cd ..'
alias ...='cd ../..'
alias inv='nvim $(fzf -m --preview="bat --color=always {}")'
alias MyPath='echo -e ${PATH//:/\\n}'


if [[ $(uname -r) =~ WSL ]]; then
    alias wopen="cmd.exe /C start 2> /dev/null"
fi

# History

HISTSIZE=100000
SAVEHIST=$HISTSIZE
setopt extended_history       # save when each command ran (history -i shows it)
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups

# Keybindings

bindkey -v
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

if [[ ! -d ${XDG_STATE_HOME}/zsh ]]; then
  mkdir -p ${XDG_STATE_HOME}/zsh
fi

if [[ -d /home/linuxbrew/.linuxbrew/bin ]]; then
  brewpath="/home/linuxbrew/.linuxbrew/bin"
else
  brewpath="/opt/homebrew/bin"
fi

if [[ -d /opt/mssql-tools18/bin ]]; then
  mssqltoolspath="/opt/mssql-tools18/bin"
fi

typeset -U path PATH
path=(
  ${HOME}/.local/bin
  ${UV_TOOL_BIN_DIR}
  ${GOPATH}/bin
  ${CARGO_HOME}/bin
  ${mssqltoolspath}
  ${brewpath}
  ${path}
)

export PATH

alias config="$(which git) --git-dir=${HOME}/.cfg/ --work-tree=${HOME}"

typeset -U fpath FPATH
fpath=(
    "${XDG_CONFIG_HOME}/zsh/zfuncs"
    "${fpath[@]}"
)
if [[ -x ${brewpath}/brew ]]; then
  fpath=("${brewpath:h}/share/zsh/site-functions" "${fpath[@]}")
fi

if ! command -v pbcopy >/dev/null 2>&1; then
    if command -v xsel >/dev/null 2>&1; then
        alias pbcopy='xsel --input --clipboard'
    else
        echo "please run brew install xsel to get pbcopy/pbpaste support"
    fi
fi
if ! command -v pbpaste >/dev/null 2>&1; then
    if command -v xsel >/dev/null 2>&1; then
        alias pbpaste='xsel --output --clipboard'
    fi
fi

zfuncs_load gitenv

zfuncs_load vconfigit

zfuncs_load lconfigit

zfuncs_load brewgroups

zfuncs_load command_not_found_handler

zfuncs_load perm

zfuncs_load --run sshconfig

zfuncs_load --run sshcontrolmaster

zfuncs_load --run dotfiles_status

zfuncs_periodic dotfiles-test 1d --run "$HOME/.local/bin/dotfiles-test"

zfuncs_periodic dotfiles-wide 30d dotfiles_status --wide

zfuncs_load nvimupdate && zfuncs_periodic nvim 7d --run nvimupdate auto

zfuncs_load emacsupdate && zfuncs_periodic emacs 7d --run emacsupdate

zfuncs_load tmuxsetup && zfuncs_periodic tmux 1d --run tmuxsetup

zfuncs_load zplugins && zfuncs_periodic plugins 1d --run zplugins update

zfuncs_load nodeupdate && zfuncs_periodic node 7d --run nodeupdate

zfuncs_load conventionsupdate && zfuncs_periodic conventions 1d --run conventionsupdate https://github.com/wfordwfu/conventions.git

# Core tools: install any that are missing, in the background
# (the groups in ~/.config/homebrew/groups hold the extras; see brewgroups).
zfuncs_load coretools && zfuncs_periodic coretools 1d --run coretools

# Load zsh completions and plugins

zfuncs_load --run completions

# Shell integrations

if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

if (( $+commands[zoxide] )); then
  eval "$(zoxide init --cmd cd zsh)"
fi

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

if (( $+commands[fnm] )); then
  eval "$(fnm env --use-on-cd)"
fi

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

if (( $+commands[uv] )); then
  eval "$(uv generate-shell-completion zsh)"
fi

if (( $+commands[pyenv] )); then
  eval "$(pyenv init -)"
fi

zfuncs_load --run sshagent

zfuncs_load --run zle_plugins
