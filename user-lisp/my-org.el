;;; my-org.el --- Ajustes pessoais do Org  -*- lexical-binding: t; -*-

;;; Commentary:

;; Funções usadas pelo `use-package org' no init.el.

;;; Code:

;;;###autoload
(defun my/org-prettify-checkboxes ()
  "Exibe checkboxes e setas como símbolos via `prettify-symbols-mode'."
  (push '("[ ]" . "☐") prettify-symbols-alist)
  (push '("[X]" . "☑") prettify-symbols-alist)
  (push '("[-]" . "⊟") prettify-symbols-alist)
  (push '("->" . ?⟶) prettify-symbols-alist)
  (push '("<-" . ?←) prettify-symbols-alist)
  (push '("<->" . ?↔) prettify-symbols-alist)
  (push '("=>" . ?⇒) prettify-symbols-alist)
  (push '("<=>" . ?⟺) prettify-symbols-alist)
  (prettify-symbols-mode 1))

(provide 'my-org)
;;; my-org.el ends here
