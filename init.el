;; -*- lexical-binding: t; -*-

;; Author: Gabriel Nogueira
;; GitHub: https://github.com/gscnogueira
;; Description: My own Emacs configuration

;;; use-package configuration
(require 'package)
(add-to-list 'package-archives
	     '("melpa" . "https://melpa.org/packages/")
	     t)
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;;; Built-in packages
(use-package emacs
  :init
  ;; Fonts
  (add-to-list 'default-frame-alist '(font . "JetBrains Mono-18"))
  ;; Setup custom file loading
  (setq custom-file (expand-file-name "custom.el" user-emacs-directory))
  (when (file-exists-p custom-file) (load custom-file nil 'nomessage))
  :hook
  ;; prog-mode
  (prog-mode . display-line-numbers-mode)
  :custom
  ;; Emacs UI:
  (inhibit-splash-screen t)
  (tool-bar-mode nil)
  (menu-bar-mode nil)
  (scroll-bar-mode nil)
  (use-dialog-box nil)	  ; Disable dialog boxes (like yes/no windows)
  (global-visual-line-mode t)	   
  (global-hl-line-mode t)	   
  ;; Emacs behaviour
  (bookmark-save-flag 1)		; always save bookmark files
  (make-backup-files nil) ; disable create backup files (files named with ~)
  (window-resize-pixelwise t) ; window resize is note done based on character size
  (frame-resize-pixelwise t) ; frame resize is note done based on character size
  (initial-major-mode 'org-mode) ; makes scratch buffer defaults to org-mode
  (major-mode 'org-mode)    ; org-mode as default mode for all buffers
  ;; Enable some nice built-in packages:
  (winner-mode t)
  (which-key-mode t)
  ;; Miscellaneous
  (column-number-mode t)	   ; Shows column number in the modeline
  (apropos-sort-by-scores t)		; Sort emacs apropos by score
  (scroll-conservatively 101) ; Avoids recentering when scrolling (>100)
  (use-package-always-ensure t) ; pacotes builtin precisam de :ensure nil
  (use-package-enable-imenu-support t) ; expõe cada pacote no imenu (C-x j)
  :config
  ;; Margin width behavior for all buffers:
  (setq-default left-margin-width 1)
  ;; No margins in prog-mode (line numbers occupy too much space)
  (add-hook 'prog-mode-hook
	    (function(lambda () (setq left-margin-width 0))))
  )

(use-package dired
  :ensure nil
  :init
  (require 'dired-x)
  :hook
  (dired-mode . dired-hide-details-mode) ; Do not display details (like ls -al).
  (dired-mode . dired-omit-mode)	 ; Omit files from directory listing.
  :custom
  (dired-omit-files "^[.#]")   ; Pattern for files to hide (dotfiles).
  (dired-create-destination-dirs 'ask) 
  (dired-kill-when-opening-new-dired-buffer t) ; Only one instance of dired.
  )

(use-package remember
  :bind
  ("C-c k" . remember)
  ("C-c l" . remember-notes)
  )


;;; Appearance
(use-package ef-themes
  :custom
  (ef-themes-italic-constructs t)
  :config
  (load-theme 'ef-dark t)
  )

(use-package doom-modeline
  :config
  (doom-modeline-mode t))

(use-package ligature
  :config
  (my/setup-ligatures)
  (global-ligature-mode t))

(use-package nerd-icons)

(use-package nerd-icons-completion
  :after marginalia
  :config
  (nerd-icons-completion-mode 1)
  (add-hook 'marginalia-mode-hook #'nerd-icons-completion-marginalia-setup))

;;; Completion

(use-package vertico
  :init
  (vertico-mode t)
  (vertico-multiform-mode t)
  :bind
  (:map vertico-map
	("C-<backspace>" . vertico-directory-delete-word)))

(use-package orderless
  :custom
  (completion-styles '(orderless basic)))

(use-package consult
  :bind
  (("C-c j"       . consult-outline)
   ("C-x j"       . consult-imenu)
   ("C-x p b"     . consult-project-buffer)
   ("C-x b"       . consult-buffer)
   ))

(use-package corfu
  :custom
  (global-corfu-mode t))

(use-package marginalia
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode 1))

;;; Navigation

(use-package avy
  :bind ("M-j" . avy-goto-char-timer))

(use-package embark
  :bind
  (("C-."   . embark-act)
   ("C-c ." . embark-act)
   ("M-."   . embark-dwim))
  :init
  ;; O evil usa C-. e M-. (repeat-pop) no estado normal. Fica em :init
  ;; para valer antes do embark ser carregado (autoload na 1ª tecla).
  (with-eval-after-load 'evil
    (evil-define-key 'normal 'global
      (kbd "C-.") #'embark-act
      (kbd "M-.") #'embark-dwim)))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(use-package evil
  :init
  (setq evil-want-keybinding nil)
  :config
  (evil-mode t)
  (evil-set-initial-state 'Info-mode 'emacs)
  (evil-set-initial-state 'dired-mode 'emacs)
  (evil-set-initial-state 'dictionary-mode 'emacs)
  (evil-set-initial-state 'agent-shell-mode 'emacs)
  (evil-set-initial-state 'agent-shell-diff-mode 'emacs)
  (evil-set-initial-state 'agent-shell-viewport-view-mode 'emacs)
  )

(use-package evil-collection
  :after evil
  :config
  (setq evil-collection-mode-list
        (remove 'org-agenda evil-collection-mode-list))
  (evil-collection-init)
  (evil-set-initial-state 'org-agenda-mode 'emacs)
  (with-eval-after-load 'ghostel
    (evil-set-initial-state 'ghostel-mode 'emacs)))


;;; Terminal Emulation

(use-package ghostel)

(use-package consult-ghostel
    :demand t
    :config (consult-ghostel-mode)
    :bind (("C-x m" . consult-ghostel)
           :map project-prefix-map
           ("m" . consult-ghostel-project)
           :map ghostel-semi-char-mode-map
           ("C-c h" . consult-ghostel-history)))

;;; Org mode

(use-package org
  :init 
  (require 'org-tempo)
  :hook
  (org-mode . org-indent-mode) ; Indent buffer according to the outline structure.
  :custom
  (org-hide-emphasis-markers t)		; Hide formatting characters.
  (org-startup-with-inline-images t)
  ;; Org babel
  (org-confirm-babel-evaluate nil)
  (org-babel-load-languages
   '((emacs-lisp . t)
     (shell . t)))
  ;; Files:
  (org-log-into-drawer nil)
  (org-agenda-todo-ignore-scheduled 'future)
  (org-agenda-skip-scheduled-if-done t)
  (org-agenda-skip-deadline-if-done t)
  (org-agenda-span 'day)
  (org-enforce-todo-dependencies t)
  (org-enforce-todo-checkbox-dependencies t)
  (org-agenda-dim-blocked-tasks t)
  (org-agenda-follow-indirect t)
  (org-hide-drawer-startup t)
  (org-agenda-clockreport-parameter-plist '(:scope agenda-with-archives :maxlevel 1 :fileskip0 t))
  (org-clock-mode-line-total 'all)
  :config
  (add-to-list 'org-tempo-keywords-alist '("t" . "title"))
  (set-face-attribute 'variable-pitch nil :family "Literata" :height 160)
  (set-face-attribute 'fixed-pitch nil :family "JetBrains Mono")
  (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-table nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-code nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-date nil :inherit 'fixed-pitch)
  (add-hook 'org-mode-hook 'variable-pitch-mode)
  (add-hook 'org-mode-hook #'my/org-prettify-checkboxes) ; user-lisp/my-org.el

  (evil-define-key 'normal org-mode-map
    "gj" #'evil-next-visual-line
    "gk" #'evil-previous-visual-line))

(use-package org-superstar
  :hook (org-mode . org-superstar-mode))

(use-package org-present)

;;; Note taking

(use-package denote
  :hook (dired-mode . denote-dired-mode)
  :bind
  (("C-c n n" . denote-open-or-create)
   ("C-c n d" . denote-date)
   ("C-c n l" . denote-link-or-create))
  :config
  (setq denote-directory (expand-file-name "~/Notes/denote"))
  (setq denote-date-prompt-use-org-read-date t)
  (denote-rename-buffer-mode 1)
  )


(use-package citar
  :custom
  (citar-bibliography '("~/Notes/zotero/zotero.bib"))
  (org-cite-global-bibliography '("~/Notes/zotero/zotero.bib"))
  (citar-library-paths '("~/zotero/storage"))
  (citar-notes-paths '("~/Notes/zotero"))
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar)
  :bind
  (:map org-mode-map
   ("C-c [" . citar-insert-citation)
   ("C-c ]" . citar-open-notes)))

;;; Git

(use-package magit)

(use-package diff-hl
  :config
  (evil-define-key 'normal 'global
    "]d" #'diff-hl-next-hunk
    "[d" #'diff-hl-previous-hunk)
  (global-diff-hl-mode t)
  )

;;; Programming

(use-package eglot
  :hook
  (python-base-mode . eglot-ensure)
  (eglot-managed-mode .
		      (lambda ()
			(eglot-inlay-hints-mode -1)) ; Avoids type hints
		      )
  :init
  (require 'markdown-ts-mode)		; Pretty documentation
  :custom
  (eglot-documentation-renderer 'markdown-ts-view-mode)
  (treesit-enabled-modes t)	       ; Use tree-siter when available
  :config
  (setq-default eglot-workspace-configuration
		'(
		  ;; Basedpyright settings:
		  :basedpyright
		  (:analysis
		   ;; Disable auto-imports
		   (:autoImportCompletions :json-false)
		   ))
		)
  )

(use-package rainbow-delimiters
  :hook
  (prog-mode . rainbow-delimiters-mode)
  )

(use-package reformatter
  :config
  (reformatter-define ruff-format
    :program "ruff"
    :args '("format" "--line-length" "88" "-"))
  (add-hook 'python-base-mode-hook #'ruff-format-on-save-mode)
  )

(use-package breadcrumb
  :hook (eglot-managed-mode . breadcrumb-local-mode))

(use-package eldoc
  :custom
  (eldoc-echo-area-use-multiline-p nil))

(use-package dockerfile-mode)

;;; Writing

(use-package writegood-mode
  :hook ((text-mode . writegood-mode)
	 (markdown-mode . writegood-mode))
  )

(use-package dictionary
  :custom
  (dictionary-server "dict.org")
  :bind
  ("C-c d" . dictionary-lookup-definition)
  )

;; ispell (correct spelling iteratively)
(use-package ispell
  :custom
  (ispell-dictionary "pt_BR,en_US")
  :config
  (ispell-set-spellchecker-params)
  (ispell-hunspell-add-multi-dic "pt_BR,en_US")
 )

;; flyspell (correct spelling on the fly)
(use-package flyspell
  :hook
  ((LaTeX-mode org-mode) . flyspell-mode)
  (prog-mode . flyspell-prog-mode)
  )

(use-package auctex
  :hook 
  (LaTeX-mode . display-line-numbers-mode)
  (LaTeX-mode . reftex-mode)
  (LaTeX-mode . TeX-source-correlate-mode)
  :custom
  (TeX-command-default "LaTeXMk")
  )

(use-package pdf-tools
  :custom
  (pdf-view-continuous t)
  :config
  (pdf-tools-install))

;;; AI Tools

(use-package agent-shell
  :ensure-system-package
  ((claude-agent-acp . "npm install -g @agentclientprotocol/claude-agent-acp"))
  :bind
  (
   ("C-c  m" . agent-shell-switch-buffer)
   ("C-c SPC" . agent-shell)
   :map agent-shell-mode-map
   ("C-c n" . agent-shell-new-shell)
   ("C-c g" . agent-shell-prompt-compose)
   ("C-c SPC" . agent-shell-toggle)
   :map agent-shell-diff-mode-map
   ("a" . agent-shell-diff-accept-all))
  :custom
  (agent-shell-header-style 'text)
  (agent-shell-show-welcome-message nil)
  (agent-shell-preferred-agent-config 'claude-code)
  (agent-shell-anthropic-default-model-id "sonnet")
  (agent-shell-anthropic-default-session-mode-id "default")
  (agent-shell-session-strategy 'prompt)
  (agent-shell-activity-group-expand-by-default 'latest)
  (agent-shell-prefer-viewport-interaction nil)
  (agent-shell-persistent-prompt-enabled nil)
  :config
  (setopt agent-shell-show-cost-indicator t)
  )

(use-package minuet
    :bind 
    (
     ("M-y" . #'minuet-complete-with-minibuffer) 
     ("M-i" . #'minuet-show-suggestion) 
     :map minuet-active-mode-map
     ("M-p" . #'minuet-previous-suggestion)
     ("M-n" . #'minuet-next-suggestion) ;
     ("C-c TAB" . #'minuet-accept-suggestion) 
     ("M-a" . #'minuet-accept-suggestion-line)
     ("M-w" . #'minuet-accept-suggestion-word)
     ("M-e" . #'minuet-dismiss-suggestion))
    :custom
    (minuet-context-window 1000)
    (minuet-n-completions 1)
    :config
    (my/minuet-use-llama-cpp) ; user-lisp/my-minuet.el
    ) 
