
# Load Bootstrap functions

if [[ -r $ZDOTDIR/bootstrap.zsh ]]; then
  source $ZDOTDIR/bootstrap.zsh
else
  print -u2 "zshrc: bootstrap.zsh missing"
fi

# Aliases

alias vim='nvim'
alias cp='cp -i'
alias mv='mv -i'
alias cat='bat'
alias ls='ls -aFh --color=always'
alias 000='chmod -R 000'
alias 644='chmod -R 644'
alias 755='chmod -R 755'
alias 777='chmod -R 777'
alias ..='cd ..'
alias ...='cd ../..'
alias inv='nvim $(fzf -m --preview="bat --color=always {}")'
alias MyPath='echo -e ${PATH//:/\\n}'


if [[ $(uname -r) =~ WSL ]]; then
    alias wopen="cmd.exe /C start 2> /dev/null"
fi

# History

HISTSIZE=5000
SAVEHIST=$HISTSIZE
HISTDUP=erase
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

if command -v uv >/dev/null 2>&1; then
  uvpath="${UV_TOOL_BIN_DIR}"
fi

typeset -U path PATH
path=(
  ${HOME}/.local/bin
  ${GOPATH}/bin
  ${CARGO_HOME}/bin
  ${uvpath}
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

zfuncs_load brewgroups

zfuncs_load command_not_found_handler

zfuncs_load --run sshconfig

zfuncs_load --run sshcontrolmaster

zfuncs_load --run dotfiles_status

zfuncs_periodic dotfiles-test 1d --run "$HOME/.local/bin/dotfiles-test"

zfuncs_periodic dotfiles-wide 30d dotfiles_status --wide

zfuncs_load nvimupdate && zfuncs_periodic nvim 7d --run nvimupdate

zfuncs_load tmuxsetup && zfuncs_periodic tmux 1d --run tmuxsetup

zfuncs_load zplugins && zfuncs_periodic plugins 1d --run zplugins update

zfuncs_load nodeupdate && zfuncs_periodic node 7d --run nodeupdate

# Core tools: install any that are missing (the groups in ~/.config/homebrew/groups hold the extras; see brewgroups).
if [[ -x ${brewpath}/brew ]]; then
  () {
    local tool
    for tool in starship fnm wget uv pipx direnv zoxide; do
      (( $+commands[$tool] )) || ${brewpath}/brew install -q $tool
    done
  }
fi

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

if [[ -v OldIP ]] && [[ ! "$TERM_PROGRAM" = "vscode" ]]; then
  cd ${HOME}
fi

if [[ -f "${HOME}/.ssh/github" ]]; then
  if [ -z "${SSH_AGENT_PID}" ]; then
    eval "$(ssh-agent -s)"
  fi
  ssh-add -q ${HOME}/.ssh/github
fi

zfuncs_load --run zle_plugins
