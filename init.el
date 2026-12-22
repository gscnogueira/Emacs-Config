
;; Author: Gabriel Nogueira
;; GitHub: https://github.com/gscnogueira
;; Description: My own Emacs configuration


(require 'package)

(add-to-list 'package-archives
	     '("melpa" . "https://melpa.org/packages/") t)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(setq use-package-always-ensure t) ; pacotes builtin precisam de :ensure nil
(setq use-package-enable-imenu-support t) ; expõe cada pacote no imenu (C-x j)

(use-package emacs
  :ensure nil
  :init
  (add-to-list 'default-frame-alist '(font . "JetBrains Mono-18"))
  (add-to-list 'default-frame-alist '(alpha-background . 100))
  (dolist (dir '("~/.local/bin/"))
    (add-to-list 'exec-path (expand-file-name dir)))
  :hook
  (prog-mode . display-line-numbers-mode)
  (prog-mode . hl-line-mode)
  :custom
  (inhibit-splash-screen t)
  (tool-bar-mode nil)
  (menu-bar-mode nil)
  (scroll-bar-mode nil)
  (recentf-mode nil)
  (global-visual-line-mode t)
  (column-number-mode t)
  (apropos-sort-by-scores t)
  (scroll-conservatively 101)
  (use-dialog-box nil)
  (treesit-enabled-modes '(python-ts-mode json-ts-mode))

  :config
  (setq-default left-margin-width 1)
  ;; Set left-margin-width to 0 on prog-mode
  (add-hook 'prog-mode-hook
	    (function(lambda () (setq left-margin-width 0)))
	    )
  (when (file-exists-p custom-file) (load custom-file nil 'nomessage))
  (setq make-backup-files nil)
  (setq frame-resize-pixelwise t)
  (setq window-resize-pixelwise t)
  (setq initial-major-mode 'org-mode) ;; org mode for initial buffer
  (setq-default major-mode 'org-mode) ;; org mode for new buffers without extension
  (setq native-comp-async-report-warnings-errors 'silent)
  (winner-mode 1)
)

(use-package dired
  :ensure nil
  :custom
  (dired-create-destination-dirs t)
  (dired-kill-when-opening-new-dired-buffer t) 
  :hook
  (dired-mode . dired-hide-details-mode)
  (dired-mode . dired-omit-mode)
  :config
  (require 'dired-x)
  (setq dired-omit-files (concat dired-omit-files "\\|^\\..+$"))
  )


(use-package ef-themes
  :config
  (load-theme 'ef-dark t)
  )

(use-package doom-modeline
  :config
  (doom-modeline-mode t))

(use-package ligature
  :config
  (ligature-set-ligatures 't '("www"))
  (ligature-set-ligatures 'eww-mode '("ff" "fi" "ffi"))
  (ligature-set-ligatures 'org-mode '("->"))
  (ligature-set-ligatures 'prog-mode '("|||>" "<|||" "<==>" "<!--" "####" "~~>" "***" "||=" "||>"
                                   ":::" "::=" "=:=" "===" "==>" "=!=" "=>>" "=<<" "=/=" "!=="
                                   "!!." ">=>" ">>=" ">>>" ">>-" ">->" "->>" "-->" "---" "-<<"
                                   "<~~" "<~>" "<*>" "<||" "<|>" "<$>" "<==" "<=>" "<=<" "<->"
                                   "<--" "<-<" "<<=" "<<-" "<<<" "<+>" "</>" "###" "#_(" "..<"
                                   "..." "+++" "/==" "///" "_|_" "www" "&&" "^=" "~~" "~@" "~="
                                   "~>" "~-" "**" "*>" "*/" "||" "|}" "|]" "|=" "|>" "|-" "{|"
                                   "[|" "]#" "::" ":=" ":>" ":<" "$>" "==" "=>" "!=" "!!" ">:"
                                   ">=" ">>" ">-" "-~" "-|" "->" "--" "-<" "<~" "<*" "<|" "<:"
                                   "<$" "<=" "<>" "<-" "<<" "<+" "</" "#{" "#[" "#:" "#=" "#!"
                                   "##" "#(" "#?" "#_" "%%" ".=" ".-" ".." ".?" "+>" "++" "?:"
                                   "?=" "?." "??" ";;" "/*" "/=" "/>" "//" "__" "~~" "(*" "*)"
                                   "\\\\\\" "://"))
  (global-ligature-mode t))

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


(use-package corfu
  :custom
  (global-corfu-mode t))

(use-package marginalia
  :bind (:map minibuffer-local-map
              ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode 1))

(use-package nerd-icons)

(use-package nerd-icons-completion
  :after marginalia
  :config
  (nerd-icons-completion-mode 1)
  (add-hook 'marginalia-mode-hook #'nerd-icons-completion-marginalia-setup))

(use-package which-key
  :config
  (which-key-mode t))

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

(use-package rainbow-delimiters
  :hook
  (prog-mode . rainbow-delimiters-mode))


(use-package ghostel)

(use-package consult-ghostel
    :demand t
    :config (consult-ghostel-mode)
    :bind (("C-x m" . consult-ghostel)
           :map project-prefix-map
           ("m" . consult-ghostel-project)
           :map ghostel-semi-char-mode-map
           ("C-c h" . consult-ghostel-history)))

(use-package remember
  :ensure nil
  :bind
  (("C-c k" . remember)
   ("C-c l" . remember-notes)))

(use-package org
  :ensure nil
  :hook ((org-mode          . org-indent-mode)
         (org-agenda-mode   . hl-line-mode)
         (org-babel-after-execute . org-redisplay-inline-images))
  :bind
  (("C-c a" . org-agenda)
   ("C-c c" . org-capture)
   )
  :custom
  (org-hide-emphasis-markers t)
  (org-startup-with-inline-images t)
  (org-confirm-babel-evaluate nil)
  (org-babel-load-languages '((emacs-lisp . t)
                              (shell . t)))
  (org-directory "~/org")
  (org-agenda-files '("~/org/todo.org" "~/org/agenda.org"))
  (org-capture-templates
   '(("k" "Tarefa" entry (file+olp "~/org/todo.org" "Inbox")
      "* TODO %?"
      :empty-lines 1)
     ))
  (org-refile-targets '((("~/org/todo.org") :maxlevel . 1)))
  (org-refile-use-outline-path 'file)
  (org-outline-path-complete-in-steps nil)
  (org-log-done 'time)
  (org-log-into-drawer nil)
  (org-agenda-todo-ignore-scheduled 'future)
  (org-agenda-skip-scheduled-if-done t)
  (org-agenda-skip-deadline-if-done t)
  (org-agenda-custom-commands
   '(("a" "Hoje + TODOs"
      ((agenda ""
               ((org-agenda-span 'day)
                ;; deadlines + timestamps; scheduled aparece só em "Planejados"
                (org-agenda-entry-types '(:deadline :timestamp :sexp))
                (org-agenda-show-all-dates nil)
                (org-agenda-overriding-header "Tempo hoje")))
       (todo "TODO|WAIT"
             ((org-agenda-overriding-header "Planejados")
              ;; só itens com data até hoje (atrasados e de hoje), os mais antigos primeiro
              (org-agenda-skip-function '(org-agenda-skip-entry-if 'notscheduled))
              (org-agenda-sorting-strategy '((todo scheduled-up priority-down category-keep)))
              (org-agenda-todo-ignore-scheduled 'future)))
       (todo "WAIT|TODO"
             ((org-agenda-overriding-header "Backlog")
              ;; WAIT antes de TODO (todo-state-down segue a ordem inversa de org-todo-keywords)
              (org-agenda-sorting-strategy '((todo todo-state-down priority-down category-keep)))
              ;; evita repetir o que já aparece na agenda de hoje
              (org-agenda-todo-ignore-scheduled 'all))))
      nil)
     ("r" "Clock report"
      ((agenda ""
               ((org-agenda-span 'day)
                (org-agenda-show-all-dates nil)
                ;; esconde as entradas, deixando só a tabela do clock report
                (org-agenda-skip-function '(org-end-of-subtree t))
                (org-agenda-overriding-header "Clock report"))))
      ((org-agenda-start-with-clockreport-mode t)
       (org-agenda-clockreport-parameter-plist
        '(:scope agenda-with-archives :maxlevel 4 :fileskip0 t :link t))))
     ("t" "Backlog"
      ((todo "TODO"))
      nil)))
  (org-agenda-span 'day)
  (org-agenda-use-time-grid t)
  (org-agenda-time-grid
   '((daily today require-timed remove-match)
     (800 1000 1200 1400 1600 1800 2000)
     " ┄┄┄┄┄ " "┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄"))
  (org-agenda-prefix-format
   '((agenda  . " %i %-12:c%?-12t % s %-6e")
     (todo    . " %i %-12:c%-6e")
     (tags    . " %i %-12:c")
     (search  . " %i %-12:c %-6e")))
  (org-todo-keywords
   '((sequence "TODO(t)" "WAIT(w)" "|" "DONE(d)")))
  (org-enforce-todo-dependencies t)
  (org-enforce-todo-checkbox-dependencies t)
  (org-agenda-dim-blocked-tasks t)
  (org-agenda-follow-indirect t)
  ;; limiares calibrados para org-deadline-warning-days = 40 (custom.el)
  (org-agenda-deadline-faces
   '((1.01 . (:inherit error :underline t))       ; vencido
     (1.0  . org-imminent-deadline)               ; hoje
     (0.97 . org-upcoming-deadline)               ; amanhã
     (0.82 . (:foreground "#d1843f"))             ; esta semana (laranja)
     (0.64 . (:inherit warning :weight normal))   ; semana que vem (amarelo)
     (0.0  . shadow)))                            ; mais de 2 semanas
  (org-hide-drawer-startup t)
  (org-agenda-clockreport-parameter-plist '(:scope agenda-with-archives :maxlevel 1 :fileskip0 t))
  (org-clock-mode-line-total 'all)
  (org-duration-units
   `(("min" . 1)
     ("h"   . 60)
     ("d"   . ,(* 60 8))        ; dia de trabalho = 8h
     ("w"   . ,(* 60 8 5))      ; semana = 5 dias
     ("m"   . ,(* 60 8 5 4))
     ("y"   . ,(* 60 8 5 4 10))))
  (org-duration-format 'h:mm)   ; clock continua em horas, não em dias de 8h
  :config
  (require 'org-tempo)
  (add-to-list 'org-tempo-keywords-alist '("t" . "title"))
  (tempo-define-template "org-date"
                          '("#+date: " (format-time-string "[%Y-%m-%d %a]") p '>)
                          "<d"
                          "Insere #+date: com a data atual"
                          'org-tempo-tags)

  (set-face-attribute 'variable-pitch nil :family "Literata" :height 160)
  (set-face-attribute 'fixed-pitch nil :family "JetBragns Mono")
  (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-table nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-code nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-date nil :inherit 'fixed-pitch)
  (add-hook 'org-mode-hook 'variable-pitch-mode)
  (add-hook 'org-mode-hook #'my/org-prettify-checkboxes) ; user-lisp/my-org.el

  ;; checkboxes concluídas ficam riscadas e cinza
  (font-lock-add-keywords
   'org-mode
   '(("^\\s-*\\(?:[-+*]\\|\\s-*[0-9]+[.)]\\)\\s-+\\[X\\]\\s-+\\(.*\\)$"
      1 '(:strike-through t :foreground "gray") append)))

  (evil-define-key 'normal org-mode-map
    "gj" #'evil-next-visual-line
    "gk" #'evil-previous-visual-line))

(use-package org-superstar
  :hook (org-mode . org-superstar-mode))

(use-package org-present)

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

(use-package org-roam
  :custom
  (org-roam-directory (expand-file-name "~/research"))
  (org-roam-node-display-template "${title:*} ${tags:20}")
  :bind (
	 ("C-c f" . org-roam-node-find)
	 ("C-c i" . org-roam-node-insert)
	 ("C-c r" . my/org-roam-menu)
	 )
  :config
  (org-roam-db-autosync-mode)
  (define-key org-mode-map (kbd "M-p") #'org-roam-dailies-goto-previous-note)
  (define-key org-mode-map (kbd "M-n") #'org-roam-dailies-goto-next-note)
  (transient-define-prefix my/org-roam-menu ()
    "Org Roam"
    [("b" "Buffer"           org-roam-buffer-toggle)
     ("t" "Dailies today"    org-roam-dailies-goto-today)
     ("d" "Dailies date"     org-roam-dailies-goto-date)]))

(use-package citar
  :custom
  (citar-bibliography '("~/zotero/library.bib"))
  (org-cite-global-bibliography '("~/zotero/library.bib"))
  (citar-library-paths '("~/zotero/storage"))
  (citar-notes-paths '("~/research"))
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar)
  :bind
  (:map org-mode-map
   ("C-c [" . citar-insert-citation)
   ("C-c ]" . citar-open-notes)))

(use-package citar-org-roam
  :after (citar org-roam)
  :custom
  (citar-org-roam-capture-template-key "r")
  (citar-org-roam-note-title-template "${title}")
  :config
  (add-to-list 'org-roam-capture-templates
               '("r" "referência" plain "%?"
                 :target (file+head
                          "%(concat (when citar-org-roam-subdir (concat citar-org-roam-subdir \"/\")) \"${citar-citekey}.org\")"
                          "#+title: ${note-title}\n#+author: ${citar-author}\n#+filetags: :artigo:\n")
                 :immediate-finish t
                 :unnarrowed t))
  (citar-org-roam-mode))

(use-package copilot
  :hook (prog-mode . copilot-mode)
  :custom
  (copilot-server-executable "copilot-language-server")
  (copilot-idle-delay nil)
  (copilot-indent-offset-warning-disable t)
  :bind (("C-c <tab>" . copilot-complete)
         :map copilot-completion-map
         ("C-c <return>" . copilot-accept-completion)
         ("C-<tab>"      . copilot-accept-completion-by-word)))

(use-package gptel
  :config
  (gptel-make-gh-copilot "Copilot")
  (setq gptel-backend (gptel-get-backend "Copilot")
	gptel-model 'gpt-4o)
  :bind
  ("C-c C-a" . gptel-add)
  ("C-c C-<return>" . gptel-menu))

(use-package agent-shell
  :ensure-system-package
  ((claude-agent-acp . "npm install -g @agentclientprotocol/claude-agent-acp"))
  :bind
  (
   ("C-c  m" . agent-shell-switch-buffer)
   ("C-c SPC" . agent-shell)
   ("C-c s o" . agent-shell-opencode-start-agent)
   ("C-c s c" . agent-shell-anthropic-start-claude-code)
   :map agent-shell-mode-map
   ("C-c n" . agent-shell-new-shell)
   ("C-c g" . agent-shell-prompt-compose)
   ("C-c SPC" . agent-shell-toggle)
   ("C-<tab>" . nil)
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


;;; Git

(use-package magit)

(use-package diff-hl
  :config
  (evil-define-key 'normal 'global
    "]d" #'diff-hl-next-hunk
    "[d" #'diff-hl-previous-hunk)
  (global-diff-hl-mode t)
  )


(use-package reformatter
  :config
  (reformatter-define ruff-format
                      :program "ruff"
                      :args '("format" "--line-length" "88" "-"))
  (add-hook 'python-base-mode-hook #'ruff-format-on-save-mode))

(use-package pyvenv
  :defer t)

(use-package eglot
  :ensure nil
  :hook ((python-base-mode . eglot-ensure)
         (eglot-managed-mode . (lambda () (eglot-inlay-hints-mode -1))))
  :init (require 'markdown-ts-mode)
  :custom
  (eglot-documentation-renderer 'markdown-ts-view-mode)
  :config
  (setq-default eglot-workspace-configuration
		'(:basedpyright (:analysis (:autoImportCompletions :json-false))))
  )

(use-package breadcrumb
  :hook (eglot-managed-mode . breadcrumb-local-mode))

(use-package eldoc
  :ensure nil
  :custom
  (eldoc-echo-area-use-multiline-p nil))

(use-package haskell-mode
  :defer t)

(use-package dockerfile-mode)

;; Writing

(use-package writegood-mode
  :hook ((text-mode . writegood-mode)
	 (markdown-mode . writegood-mode))
  )
(use-package dictionary
  :ensure nil
  :custom
  (dictionary-server "dict.org")
  :bind
  ("C-c d" . dictionary-lookup-definition)
  )

(use-package ispell
  :ensure nil
  :custom
  (ispell-dictionary "pt_BR,en_US")
  :config
  (ispell-set-spellchecker-params)
  (ispell-hunspell-add-multi-dic "pt_BR,en_US")
 )

(use-package auctex
  :hook ((LaTeX-mode . display-line-numbers-mode)
         (LaTeX-mode . reftex-mode)
         (LaTeX-mode . TeX-source-correlate-mode)
         (LaTeX-mode . flyspell-mode))
  :custom
  (TeX-command-default "LaTeXMk")
  )

(use-package pdf-tools
  :custom
  (pdf-view-continuous t)
  (pdf-view-midnight-colors '("#ffffff" . "#000000"))

  :config
  (pdf-tools-install))

(use-package ledger-mode
  :defer t)

(use-package avy
  :bind ("M-j" . avy-goto-char-timer))
