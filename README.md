# dotfiles

This project is my attempt at a rising tide for all boats.  The goal is to make a base configuration that works in as many situations as possible.  It will give as much capability as it can, but if something isn't available fail gracefully.  The main requirement is function.

## Getting Started

### Prerequisites

- Homebrew (strongly recommended) - while a popular application manager for Mac, brew is quite capable on Linux as well. The install script can be found at https://brew.sh/.
- ZSH - if you are running a recent Mac, you should be running zsh already.  If Debian, you can install via APT (`sudo apt install zsh`).  You should also change your default shell (`chsh --shell $(which zsh)` or `sudo chsh --shell $(which zsh) $USER`).  It's also possible to install zsh using brew.
- Git - Probably best to install via brew `/home/linuxbrew/.linuxbrew/bin/brew install git`

### Why Homebrew?  This isn't a Mac

I may come across a better solution in the future, but prior to this I would write a bunch of ansible scripts to install applications the "right" way, which typically included adding some repo to apt and a slightly different solution for yum and so forth.  This isn't a terrible solution and if it's something I want to install on a production server for instance, sure I'd probably go this way.  But in the use case of a user space where I want to have the newest version without any hassle and install on many different distros, Homebrew works great.  The only limitation I'm aware of is the "--cask" option doesn't work on Linux, but my understanding is that is really intended to solve a Mac problem.

### How to install

[How to Store Dotfiles](https://atlassian.com/git/tutorials/dotfiles) - I strongly recommend you read this.  The quick instructions to install this repo are as follows:
- back up anything in your home directory.  even if you just create a directory that doesn't exist in the current project(.backup or something) and move everything there.
- `alias config='/usr/bin/git --git-dir=$HOME/.cfg/ --work-tree=$HOME'`
- `mkdir -p $HOME/.cfg`
- `git clone --bare https://github.com/wfordwfu/dotfiles.git $HOME/.cfg`
- `config checkout`
- `config config --local status.showUntrackedFiles no`

## How it's organized

- `.zshenv` only sets environment variables (mostly XDG paths).
- `.config/zsh/.zshrc` reads top to bottom as a list of what the shell sets up. Most of the work lives in small functions it loads.
- `.config/zsh/bootstrap.zsh` holds the shared helpers `.zshrc` relies on, and is kept small:
  - `zfuncs_load [--run] <name>` loads a function from `zfuncs/` (and runs it with `--run`), and names the function if anything fails.
  - `zfuncs_periodic <name> <interval> [--run] <command>` does something at most once per interval. With `--run` it runs in the background and logs to `~/.local/state/zsh/periodic/`. Without it, it prints a reminder.
- `.config/zsh/zfuncs/` has one function per file, named after the file. Helpers start with `_`. Commands from `.config/zsh/approved-commands` are called with `command` so aliases can't change them, and anything else is checked before it's used.
- `.config/nvim/` keeps its own settings and keymaps free of plugins. Each plugin is one file in `lua/pack/`, loaded on its own with Neovim's built-in `vim.pack`, so a broken plugin is reported and skipped instead of breaking the editor. Settings for one file type live in `after/ftplugin/<filetype>.lua`.
- `.config/homebrew/groups/` splits tools into small groups (`everyday`, `k8s`, `cloud`, …), each a Brewfile. A handful of core tools (starship, zoxide, direnv, fnm, uv, pipx, wget) are installed by `.zshrc` itself if they're missing; everything else comes from the groups.
- `.local/bin/` holds standalone scripts like `dotfiles-test` and `bmks`.
- `.config/git/hooks/` holds the git hooks every repo on the machine uses (see Conventions and commits).
- `.config/emacs/` is a small Emacs setup: everything Emacs writes on its own goes to the XDG state and data folders, never the config folder.

## Conventions and commits

Conventions this repo follows, starting with commit messages, live in [wfordwfu/conventions](https://github.com/wfordwfu/conventions), each with references to where it comes from. Commits here follow its [commit convention](https://github.com/wfordwfu/conventions/tree/main/git/commits/1).

Two git hooks in `.config/git/hooks/` apply it to every repo on the machine (`core.hooksPath` points there):

- `prepare-commit-msg` fills in the footer, and lists the types and the scopes
  the repo has used as comments in the editor.
- `commit-msg` checks the message and refuses one that doesn't follow the
  convention, saying why. `git commit --no-verify` skips it once.

The hooks read a local copy of conventions that `conventionsupdate` keeps in `~/.cache/conventions/`, so committing never waits on the network. Any tool that runs `git commit` gets them: the shell, lazygit (`C` opens the editor), fugitive in Neovim, or Magit in Emacs. For the dotfiles themselves, `vconfigit` opens fugitive and `lconfigit` opens lazygit.

## Homebrew groups

`brewgroups` lists the groups with their package counts, and installs the ones a machine needs:

```sh
brewgroups                    # list the groups
brewgroups install k8s cloud  # install one or more groups
brewgroups install --all      # install everything
```

Each group is a plain Brewfile. When a package's command has a different name, a comment says so, for example `brew 'ripgrep'  # provides: rg`.

If you type a command that isn't installed but is in a group, the shell says which group to install:

```
zsh: command not found: k9s
  'k9s' comes from 'k9s' in your k8s group: brewgroups install k8s
```

## Keeping it current

Background tasks are the `zfuncs_periodic … --run` lines near the end of `.zshrc`: each runs when a new shell opens, at most once per its interval, and each function's header says what it does. They include the plugin updaters for zsh, tmux, Neovim and Emacs, Node's LTS, the conventions cache, and `dotfiles-test`.

- If a task fails, the next shell says so and shows where the log is. To re-run it, delete its `.stamp` file in `~/.local/state/zsh/periodic/`.
- New shells also mention any uncommitted changes in the repo. Review with `config diff`, then commit.
- Neovim's plugin lockfile is kept per machine, not in the repo. Before each update, `nvimupdate` saves it to `~/.local/state/nvim/pack-lock/`. `nvimupdate restore` goes back to the last saved one and holds background updates for 30 days; `nvimupdate` by hand updates sooner.
- Once a month, a new shell reminds you to run `dotfiles_status --wide`, which lists anything untracked in `.config` and `.local`. Day to day, only `.config/zsh`, `.config/nvim` and `.local/bin` are checked. Files that should stay out go in `.gitignore`, or in `~/.cfg/info/exclude` for anything that shouldn't be public.

## Testing

`dotfiles-test` (in `.local/bin`) checks the rules above: the zfuncs structure, that startup functions work on a fresh machine without the network, and that Neovim still starts when a plugin is broken. Run it any time; it also runs daily in the background.

## Bookmarks

`bmks` keeps bookmarks as Markdown notes in the same shape Obsidian's Web Clipper uses (`title`, `source`, `created`, `tags` properties), so bookmarks saved from the browser and from the terminal look the same. With `OBSIDIAN_PATH` set they live in `$OBSIDIAN_PATH/bookmarks`; otherwise in `~/.local/share/bmks`.

```sh
bmks add [url]   # add one; with no url, use the clipboard. Offers the page's title as the default.
bmks             # pick bookmarks and open them
bmks ls [tag]    # list all, or those with a tag
bmks copy        # pick and copy URLs
bmks edit        # pick and open the notes in $EDITOR
bmks del         # pick and move the notes to the vault's .trash
```

## Markdown in Neovim

Markdown buffers get spell checking, folding by heading (`za`), and soft wrapping for prose (vim-pencil when it's loaded, built-in wrapping otherwise). `<Leader>mp` previews the buffer with `glow` in a new tab; `q` closes it.

## Stack

- [zsh](https://www.zsh.org/)
- [git](https://git-scm.com/)
- [Homebrew](https://brew.sh/)
- [Neovim](https://neovim.io/)
- [Obsidian](https://obsidian.md/)

## Reference

- [conventions](https://github.com/wfordwfu/conventions): the conventions this repo follows
- [GitHub does dotfiles](https://dotfiles.github.io)
- [How to Store Dotfiles](https://atlassian.com/git/tutorials/dotfiles)
- [XDG Base Directory](https://wiki.archlinux.org/title/XDG_Base_Directory)
- [DevBox](https://www.jetify.com/devbox/docs/)
