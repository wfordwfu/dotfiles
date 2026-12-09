;;; early-init.el --- where Emacs keeps its own files  -*- lexical-binding: t; -*-
;; Emacs reads this first, before it sets up installed packages, so the package
;; folder has to be named here. Everything Emacs writes on its own goes to the XDG
;; state and data folders, never this config folder, so nothing in the dotfiles
;; shows up as changed or untracked.

(defconst my-state-dir
  (expand-file-name "emacs/" (or (getenv "XDG_STATE_HOME") "~/.local/state"))
  "Where Emacs keeps files it writes as you work: backups, auto-saves, history.")

(defconst my-data-dir
  (expand-file-name "emacs/" (or (getenv "XDG_DATA_HOME") "~/.local/share"))
  "Where Emacs keeps installed packages.")

(setq package-user-dir (expand-file-name "elpa" my-data-dir))
