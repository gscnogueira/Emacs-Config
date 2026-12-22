;; -*- lexical-binding: t; -*-

(defconst my/ligatures-prog
  '("|||>" "<|||" "<==>" "<!--" "####" "~~>" "***" "||=" "||>"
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
    "\\\\\\" "://")
  "Ligatures for `prog-mode'.")

(defconst my/ligatures-alist
  `((t . ("www"))
    (eww-mode . ("ff" "fi" "ffi"))
    (org-mode . ("->"))
    (prog-mode . ,my/ligatures-prog))
  "Alist of (MODES . LIGATURES) passed to `ligature-set-ligatures'.")

(declare-function ligature-set-ligatures "ligature")

;;;###autoload
(defun my/setup-ligatures ()
  "Apply `my/ligatures-alist'.  Call after the `ligature' package is loaded."
  (pcase-dolist (`(,modes . ,ligs) my/ligatures-alist)
    (ligature-set-ligatures modes ligs)))

(provide 'my-ligature)
