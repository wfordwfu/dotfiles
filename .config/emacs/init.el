;;; init.el --- Emacs, kept small  -*- lexical-binding: t; -*-
;; Packages are installed by emacsupdate in the background, never here at startup.
;; Anything optional is set up only when it's installed, so plain Emacs always works.
;; my-state-dir and my-data-dir come from early-init.el.

;; Anything else Emacs writes on its own (project lists, bookmarks, network
;; security records) builds its path from this, so it lands in the state folder too.
(setq user-emacs-directory my-state-dir)

;; Backups and auto-saves go to the state folder, not next to the files you edit.
(setq backup-directory-alist `(("." . ,(expand-file-name "backups/" my-state-dir))))
(let ((auto-saves (expand-file-name "auto-save/" my-state-dir)))
  (make-directory auto-saves t)  ; Emacs won't create this one itself
  (setq auto-save-file-name-transforms `((".*" ,auto-saves t))
        auto-save-list-file-prefix (expand-file-name ".saves-" auto-saves)))

;; Settings changed through Emacs's menus stay on this machine;
;; this file stays the single source of truth.
(setq custom-file (expand-file-name "custom.el" my-state-dir))
(load custom-file t t)

;; Packages to have installed. emacsupdate installs and upgrades these in the
;; background; set after custom.el loads, so this list wins.
(setq package-selected-packages '(magit))

;; Magit's menus (transient) remember history and settings; keep them with the rest of the state.
(setq transient-history-file (expand-file-name "transient/history.el" my-state-dir)
      transient-levels-file (expand-file-name "transient/levels.el" my-state-dir)
      transient-values-file (expand-file-name "transient/values.el" my-state-dir))

;; Spell checking while writing prose (Org, plain text), when aspell is installed.
(when (executable-find "aspell")
  (setq ispell-program-name "aspell")
  (add-hook 'text-mode-hook #'flyspell-mode))

;; Magit, once emacsupdate has installed it: C-x g opens its status window.
;; Nothing to set up here.
