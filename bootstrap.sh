#!/usr/bin/env bash
# bootstrap.sh: set up these dotfiles in a GitHub Codespace.
#
# Codespaces copies this repo into a new codespace and runs this script.
# It does what the README's install steps do, without needing the network:
#   1. turns that copy into the bare repo at ~/.cfg
#   2. checks the files out into $HOME, moving anything in the way to a backup folder
#   3. makes zsh the login shell
#   4. has interactive bash hand over to zsh (VS Code's terminal may start bash anyway)
# Safe to run again. Plugins and core tools arrive in the background the first
# time a zsh shell opens.

set -euo pipefail

if [[ ${CODESPACES:-} != true ]]; then
  echo "bootstrap.sh: this script is for GitHub Codespaces; elsewhere, follow the README." >&2
  exit 1
fi

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cfg="$HOME/.cfg"
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
config() { git --git-dir="$cfg" --work-tree="$HOME" "$@"; }

echo "bootstrap.sh: setting up dotfiles from $repo_dir"

# 1. The bare repo, copied from the clone Codespaces already made.
if [[ ! -d $cfg ]]; then
  git clone --quiet --bare "$repo_dir" "$cfg"
  # Point it back at GitHub, so pulls and pushes work as usual.
  config remote set-url origin "$(git -C "$repo_dir" remote get-url origin)"
  config config --local status.showUntrackedFiles no
fi

# 2. Check out into $HOME. Files that would be overwritten are moved aside first.
if ! config checkout --quiet 2>/dev/null; then
  mapfile -t conflicts < <(config checkout 2>&1 | sed -n 's/^\t//p')
  for f in "${conflicts[@]}"; do
    mkdir -p "$backup/$(dirname "$f")"
    mv "$HOME/$f" "$backup/$f"
    echo "bootstrap.sh: moved existing ~/$f to $backup/"
  done
  config checkout --quiet
fi

# 3. zsh as the login shell.
if ! command -v zsh >/dev/null; then
  if command -v apt-get >/dev/null; then
    echo "bootstrap.sh: installing zsh"
    sudo apt-get update -qq
    sudo apt-get install -y -qq zsh
  else
    echo "bootstrap.sh: zsh isn't installed and apt-get isn't available; install zsh by hand." >&2
    exit 1
  fi
fi
zsh_path=$(command -v zsh)
if [[ $(getent passwd "$USER" | cut -d: -f7) != "$zsh_path" ]]; then
  sudo chsh -s "$zsh_path" "$USER"
fi

# 4. VS Code's terminal can start bash whatever the login shell is, so have
#    interactive bash replace itself with zsh. Added once; scripts aren't affected.
marker='# dotfiles: interactive bash hands over to zsh'
if ! grep -qF "$marker" "$HOME/.bashrc" 2>/dev/null; then
  cat >> "$HOME/.bashrc" <<EOF

$marker (added by bootstrap.sh)
if [[ \$- == *i* && -z \${ZSH_VERSION:-} ]] && command -v zsh >/dev/null; then
  exec zsh -l
fi
EOF
  echo "bootstrap.sh: interactive bash will now switch to zsh"
fi

echo "bootstrap.sh: done. Open a new terminal to start zsh."
