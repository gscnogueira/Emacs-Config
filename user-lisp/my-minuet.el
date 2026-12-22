;;; my-minuet.el --- Ajustes pessoais do minuet  -*- lexical-binding: t; -*-

;;; Commentary:

;; Configura o minuet para usar um llama-server local e o inicia sob
;; demanda.  `my/minuet-use-llama-cpp' é chamada no `:config' do
;; `use-package minuet' no init.el e instala `my/llama-server-ensure'
;; como advice antes dos comandos do minuet: se o servidor já responde,
;; não faz nada; senão, inicia o processo e espera o modelo carregar.

;;; Code:

(require 'url)

(defvar url-http-response-status)

(defvar my/llama-server-command
  '("~/Projects/llama.cpp/build/bin/llama-server"
    "--fim-qwen-3b-default" "-ngl" "99" "-fa" "on" "-c" "8192")
  "Comando usado para iniciar o llama-server.")

(defvar my/llama-server-port 8012
  "Porta em que o llama-server escuta.")

(defvar my/llama-server-timeout 60
  "Segundos máximos de espera para o llama-server ficar pronto.")

(defun my/llama-server--status ()
  "Retorna o status HTTP de /health, ou nil se o servidor não responde.
200 significa pronto; 503 significa que ainda está carregando o modelo."
  (condition-case nil
      (let ((buf (url-retrieve-synchronously
                  (format "http://127.0.0.1:%d/health" my/llama-server-port)
                  t t 1)))
        (when buf
          (unwind-protect
              (with-current-buffer buf url-http-response-status)
            (kill-buffer buf))))
    (error nil)))

;;;###autoload
(defun my/llama-server-start ()
  "Inicia o llama-server como processo filho do Emacs."
  (interactive)
  (if (process-live-p (get-process "llama-server"))
      (message "llama-server já está rodando")
    (make-process
     :name "llama-server"
     :buffer "*llama-server*"
     :command (cons (expand-file-name (car my/llama-server-command))
                    (cdr my/llama-server-command))
     :noquery t)
    (message "llama-server iniciado (log em *llama-server*)")))

;;;###autoload
(defun my/llama-server-stop ()
  "Encerra o llama-server iniciado pelo Emacs."
  (interactive)
  (let ((proc (get-process "llama-server")))
    (if (not (process-live-p proc))
        (message "llama-server não está rodando pelo Emacs")
      (interrupt-process proc)
      (message "llama-server encerrado"))))

;;;###autoload
(defun my/llama-server-ensure (&rest _)
  "Garante que o llama-server está pronto, iniciando-o se preciso.
Aceita e ignora argumentos para poder ser usada como advice."
  (let ((status (my/llama-server--status)))
    (unless (eq status 200)
      ;; Só inicia se nada responde na porta; um 503 indica um servidor
      ;; (talvez externo ao Emacs) ainda carregando o modelo.
      (unless status
        (my/llama-server-start))
      (message "Aguardando llama-server carregar o modelo...")
      (let ((deadline (+ (float-time) my/llama-server-timeout))
            (proc (get-process "llama-server")))
        (while (not (eq (my/llama-server--status) 200))
          (when (and proc (not (process-live-p proc)))
            (user-error "llama-server terminou; veja o buffer *llama-server*"))
          (when (> (float-time) deadline)
            (user-error "llama-server não ficou pronto em %ds"
                        my/llama-server-timeout))
          (sleep-for 0.3)))
      (message "llama-server pronto"))))

;;; Minuet

(defvar minuet-provider)
(defvar minuet-openai-fim-compatible-options)
(declare-function minuet-set-optional-options "minuet")

(defun my/minuet-llama-cpp-fim-qwen-prompt (ctx)
  "Monta o prompt FIM do Qwen a partir do contexto CTX do minuet."
  (format "<|fim_prefix|>%s\n%s<|fim_suffix|>%s<|fim_middle|>"
          (plist-get ctx :language-and-tab)
          (plist-get ctx :before-cursor)
          (plist-get ctx :after-cursor)))

;;;###autoload
(defun my/minuet-use-llama-cpp ()
  "Configura o minuet para usar o llama-server local.
Deve ser chamada depois que o minuet carregar (no `:config')."
  (setq minuet-provider 'openai-fim-compatible)

  ;; O llama-server ignora modelo e chave, mas o minuet exige valores:
  ;; :api-key é o nome de uma variável de ambiente que precisa existir.
  (let ((opts minuet-openai-fim-compatible-options))
    (plist-put opts :end-point
               (format "http://localhost:%d/v1/completions" my/llama-server-port))
    (plist-put opts :name "Llama.cpp")
    (plist-put opts :api-key "TERM")
    (plist-put opts :model "PLACEHOLDER"))

  ;; O llama.cpp não suporta a opção `suffix' no FIM, então ela é
  ;; desativada e os tokens especiais do Qwen são montados no prompt.
  ;; (Usa `minuet-set-optional-options' e não `minuet-set-nested-plist'
  ;; porque esta é uma macro, e o arquivo é compilado sem o minuet
  ;; carregado.)
  (minuet-set-optional-options minuet-openai-fim-compatible-options
                               :suffix nil :template)
  (minuet-set-optional-options minuet-openai-fim-compatible-options
                               :prompt #'my/minuet-llama-cpp-fim-qwen-prompt
                               :template)

  ;; Limitar o tamanho das sugestões (padrão: sem limite no servidor):
  ;; (minuet-set-optional-options minuet-openai-fim-compatible-options
  ;;                              :max_tokens 56)

  ;; Sobe o llama-server sob demanda antes de pedir sugestões.
  (advice-add 'minuet-show-suggestion :before #'my/llama-server-ensure)
  (advice-add 'minuet-complete-with-minibuffer :before #'my/llama-server-ensure))

(provide 'my-minuet)
;;; my-minuet.el ends here
