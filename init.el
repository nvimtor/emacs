;; -*- lexical-binding:t; no-byte-compile:t -*-

(setq my/home (getenv "HOME"))

(dolist (directory '("~/.emacs.d.local/auto-saves" "~/.emacs.d.local/backups"
                     "~/.emacs.d.local/tramp-autosave" "~/.emacs.d.local/org"
                     "~/.emacs.d.local/gpt/prompts" "~/.emacs.d.local/themes"
                     "~/org-roam"))
  (make-directory directory t))

;; NOTE buffer murderer
(defun my/count-windows-for-buffer (buffer)
  (length (delq nil (mapcar (lambda (window)
                              (when (eq (window-buffer window) buffer)
                                window))
                            (window-list)))))

(defun my/kill-buffer-advice (orig-fun &rest args)
  (let* ((buffer (or (car args) (current-buffer)))
         (window (get-buffer-window buffer)))
    (apply orig-fun args)
    (when window
      (let ((new-buffer (window-buffer window)))
        (when (and (not (eq buffer new-buffer))
                   (> (my/count-windows-for-buffer new-buffer) 1))
          (delete-window window))))))

(advice-add 'kill-buffer :around #'my/kill-buffer-advice)

(use-package emacs
  :delight
  (eldoc-mode)
  (visual-line-mode)
  (auto-revert-mode)
  :config
  ;; don't save back to nix store
  (setq custom-file (make-temp-name "/tmp/"))
  (setq custom-safe-themes t)

  (setq tab-bar-show nil)
  (menu-bar-mode -1)
  (setq history-delete-duplicates t)
  (setq warning-minimum-level :emergency)

  (setq confirm-kill-processes nil)

  (setq window-min-width 20)

  (winner-mode t)

  (customize-set-variable 'even-window-sizes nil)     ; avoid resizing

  (setq comint-buffer-maximum-size 2048)
  (setq ffap-machine-p-known 'reject)
  (setq confirm-nonexistent-file-or-buffer nil)

  (setq find-file-suppress-same-file-warnings t)

  (setq find-file-visit-truename t
  vc-follow-symlinks t)

  (setq kill-buffer-delete-auto-save-files t)

  (setq revert-without-query (list ".")
  auto-revert-stop-on-user-input nil
  auto-revert-verbose t)

  (setq global-auto-revert-non-file-buffers t)

  (setq ad-redefinition-action 'accept)

  (setq warning-suppress-types '((lexical-binding)))

  (setq enable-recursive-minibuffers t)
  (setq inhibit-startup-message t)
  (setq initial-scratch-message "")

  (defalias 'yes-or-no-p 'y-or-n-p)

  (setq mode-line-mule-info nil)
  (setq mode-line-modified nil)

  (setq line-number-mode t)
  (setq column-number-mode t)

  (setq create-lockfiles nil)

  (setq delete-by-moving-to-trash t)

  (global-hl-line-mode)

  (setq auto-save-default t)
  (setq auto-save-include-big-deletions t)

  (setq backup-by-copying nil
  backup-directory-alist '(("." . "~/.emacs.d.local/backups"))
  delete-old-versions t
  kept-new-versions 6
  kept-old-versions 2
  version-control t)

  (setq auto-save-file-name-transforms '((".*" "~/.emacs.d.local/auto-saves/" t)))

  ;; Disable audible bell
  (setq ring-bell-function 'ignore)

  ;; Indentation
  (setq-default indent-tabs-mode nil)
  (setq-default tab-width 2)
  (add-hook 'prog-mode-hook (lambda () (setq indent-tabs-mode nil)))

  ;; Line Numbers
  (setq display-line-numbers-type 'relative)
  (global-display-line-numbers-mode nil)

  ;; Disable toolbar and scrollbar
  (tool-bar-mode -1)
  (scroll-bar-mode -1)
  (setq frame-title-format "🧙")
  ;; (setq frame-title-format (concat "emacs@" (getenv "USER")))
  )

(use-package tramp
  :config
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path)

  (add-to-list 'tramp-remote-path "~/.nix-profile/bin" t)

  (setq vc-handled-backends '(Git))

  (customize-set-variable
   'tramp-ssh-controlmaster-options
   (concat
    "-o ControlPath=/tmp/ssh-ControlPath-%%r@%%h:%%p "
    "-o ControlMaster=auto -o ControlPersist=yes"))

  (setq tramp-auto-save-directory
        "~/.emacs.d.local/tramp-autosave")

  (setq remote-file-name-inhibit-locks t
        tramp-use-scp-direct-remote-copying t
        remote-file-name-inhibit-auto-save t
        remote-file-name-inhibit-auto-save-visited t)

  (setq tramp-copy-size-limit (* 1024 1024) ;; 1MB
        tramp-inline-compress-start-size 1000
        tramp-verbose 1)

  (connection-local-set-profile-variables
   'remote-direct-async-process
   '((tramp-direct-async-process . t)))

  (connection-local-set-profiles
   '(:application tramp :protocol "scp")
   'remote-direct-async-process)

  (setq magit-tramp-pipe-stty-settings 'pty)
  (with-eval-after-load 'tramp
    (with-eval-after-load 'compile
      (remove-hook 'compilation-mode-hook #'tramp-compile-disable-ssh-controlmaster-options))))

(use-package evil
  :ensure t
  :init
  (setq evil-want-minibuffer t)
  (setq evil-want-integration t) ; necessary for evil-collection
  (setq evil-want-keybinding nil)
  :config
  (setq evil-insert-state-message nil)
  (setq evil-visual-state-message nil)

  (evil-mode 1)

  (setq evil-collection-key-blacklist '("h" "j" "k" "l"))

  (evil-set-initial-state 'messages-buffer-mode 'normal)
  (evil-set-initial-state 'dashboard-mode 'normal)
  (evil-set-initial-state 'eshell-mode 'insert)
  (evil-set-initial-state 'magit-diff-mode 'insert)

  (with-eval-after-load 'shell
    (evil-define-key 'insert shell-mode-map
      (kbd "RET") #'comint-send-input
      (kbd "<return>") #'comint-send-input)))

(use-package evil-collection
  :ensure t
  :after evil
  :delight (evil-collection-unimpaired-mode)
  :custom
  (evil-collection-setup-minibuffer t)
  (evil-collection-repl-submit-state 'insert)
  :config
  (evil-collection-init)
  (evil-collection-info-setup)

  (require 'ovpn-mode nil t)
  (defvar ovpn-mode-map)
  (defconst evil-collection-ovpn-mode-maps '(ovpn-mode-map))

  (defun evil-collection-ovpn-mode-setup ()
    "Set up `evil' bindings for `ovpn-mode'."
    (evil-collection-define-key 'normal 'ovpn-mode-map
      "s" 'ovpn-mode-start-vpn
      "n" 'ovpn-mode-start-vpn-with-namespace
      "q" 'ovpn-mode-stop-vpn
      "r" 'ovpn-mode-restart-vpn
      "i" 'ovpn-mode-info-vpn
      "$" 'ovpn-mode-buffer-vpn
      "o" 'ovpn-mode-edit-vpn
      "~" 'ovpn-mode-dir-filter
      "d" 'ovpn-mode-dir-set
      "a" 'ovpn-mode-active
      "J" 'ovpn-mode-ipv6-linux-toggle
      "T" 'ovpn-mode-spawn-term-in-namespace
      "B" 'ovpn-mode-spawn-browser-in-namespace
      "ZZ" 'quit-window
      "ZQ" 'evil-quit))

  (evil-collection-ovpn-mode-setup))

(use-package exec-path-from-shell
  :ensure t
  :if (or (daemonp) (display-graphic-p))
  :config
  (dolist (var '("SSH_AUTH_SOCK"
     "SSH_AGENT_PID"
     "KUBECONFIG"
     "XDG_DATA_DIRS"
     "XDG_CONFIG_DIRS"
     "__fish_nixos_env_preinit_sourced"
     "NIX_USER_PROFILE_DIR"
     "NIX_SSL_CERT_FILE"
     "NIX_PROFILES"
     "NIX_PATH"
     "PINENTRY_PROGRAM"
     "PASSWORD_STORE_DIR"
     "PASSWORD_STORE_KEY"
     "RUST_SRC_PATH"))
    (add-to-list 'exec-path-from-shell-variables var))
  (exec-path-from-shell-initialize)
  (when (bound-and-true-p my/bundled-tool-path)
    (exec-path-from-shell-setenv
     "PATH" (concat my/bundled-tool-path path-separator (getenv "PATH")))))

(use-package gcmh
  :ensure t
  :delight (gcmh-mode)
  :config
  (gcmh-mode 1))

(use-package nix-ts-mode
  :ensure t
  :mode "\\.nix\\'")

(use-package prog-mode
  :config
  (global-prettify-symbols-mode 1)
  (setq grettify-symbols-unprettify-at-point 'right-edge))

(use-package whitespace
  :hook (before-save . whitespace-cleanup))

(use-package hydra
  :ensure t
  :demand t
  :config
  (defhydra my/hydra-window-resize (:color pink :hint nil)
    "
    ⚙️ Window Resize
    "
    ("<left>"  framer-decrease-width "shrink/enlarge-left")
    ("<right>" framer-increase-width "shrink/enlarge-right")
    ("<up>"    framer-increase-height "shrink/enlarge-up")
    ("<down>"  framer-decrease-height "shrink/enlarge-down")
    ("<escape>" nil "cancel" :color blue)))

(use-package general
  :ensure t
  :demand t
  :config
  (general-evil-setup)

  (general-create-definer my/leader-key
    :states '(normal visual motion emacs)
    :keymaps 'override
    :prefix "SPC")

  (general-create-definer my/leader-bracket
    :states 'normal
    :prefix "[")

  (general-create-definer my/leader-bracket-right
    :states 'normal
    :prefix "]")

  (defvar describe-prefix-map
    (let ((map (make-sparse-keymap)))
      (define-key map "f" 'describe-function)
      (define-key map "v" 'describe-variable)
      (define-key map "k" 'describe-keymap)
      (define-key map "K" 'describe-keymap)
      (define-key map "m" 'describe-mode)
      (define-key map "s" 'describe-symbol)
      map)
    "Keymap for describe commands.")

  (my/leader-key "d" '(:keymap describe-prefix-map))

  (defvar evaluate-prefix-map
    (let ((map (make-sparse-keymap)))
      (define-key map "r" 'eval-region)
      (define-key map "f" 'eval-defun)
      (define-key map "b" 'eval-buffer)
      map)
    "Keymap for evaluate commands.")

  (defun my/duplicate-current-buffer ()
    (interactive)
    (switch-to-buffer-other-window (current-buffer)))

  (defvar-keymap buffer-prefix-map
    :doc "Keymap for buffer commands."
    "b" 'my/duplicate-current-buffer
    "d" 'kill-current-buffer)

  (my/leader-key "b" '(:keymap buffer-prefix-map))
  (my/leader-key "e" '(:keymap evaluate-prefix-map))

  ;; NOTE
  (defmacro my/general-cond (keymap-sym &rest bindings)
    "Generate a :keymaps form for general.el with conditional bindings.

KEYMAP-SYM is the symbol of the keymap, e.g., 'embark-file-map.
BINDINGS is a list of lists, each of the form (KEY NEW-COMMAND CONDITION).

Example of use in `use-package`:
  :general
  (my-general-conditional-keybindings 'embark-file-map
    (\"x\" 'my/grep-exclude-file '(bound-and-true-p grep-mode))
    (\"y\" 'my/other-command   '(some-other-condition)))"
    (let ((keymap-var (cadr keymap-sym))) ; Extracts `embark-file-map` from `'embark-file-map`
      `(:keymaps ,keymap-sym
     ,@(mapcan (lambda (binding)
           (let ((key (nth 0 binding))
           (new-cmd (nth 1 binding))
           (condition (nth 2 binding)))
             ;; This list becomes part of the :keymaps property list
             (list key `(lambda ()
              (interactive)
              (let ((original-cmd (lookup-key ,keymap-var (kbd ,key))))
                (call-interactively
                 (if ,condition
               ',new-cmd
             original-cmd)))))))
         bindings)))))



(use-package ace-window
  :ensure t
  :demand t
  :after hydra
  :commands ace-window
  :config
  (setq aw-dispatch-always t)
  (setq aw-background nil)

  (defun my/ace-window-hydra-resize (window)
    "Call the hydra-window-resize/body after selecting a WINDOW."
    (select-window window)
    (mwr-hydra-start-resize))

  (add-to-list 'aw-dispatch-alist '(?r my/ace-window-hydra-resize "Resize Window"))

  (delq (nth 1 aw-dispatch-alist) aw-dispatch-alist)

  (defun my/aw-delete-window (window &optional kill-buffer)
    "Delete window WINDOW or close minibuffer if WINDOW is the minibuffer.
When KILL-BUFFER is non-nil, also kill the buffer."
    (if (window-minibuffer-p window)
  (if (active-minibuffer-window)
      (abort-recursive-edit)
    (message "No active minibuffer to close."))
      (aw-delete-window window kill-buffer)))
  (add-to-list 'aw-dispatch-alist '(?x my/aw-delete-window "Delete Window"))

  (defun my/aw-kill-buffer (window &optional kill-buffer)
    (let ((buffer (window-buffer window)))
      (when buffer
  (with-current-buffer buffer
    (kill-buffer buffer)))))
  (add-to-list 'aw-dispatch-alist '(?k my/aw-kill-buffer "Kill Buffer"))

  ;; NOTE hydra to stack ace-window commands
  ;; (defmacro my/define-ace-window-hydra ()
  ;;   `(defhydra my/hydra-ace-window ()
  ;;      ,@(mapcar
  ;;   (lambda (entry)
  ;;     (let ((key (char-to-string (nth 0 entry)))
  ;;     (func (nth 1 entry))
  ;;     (desc (nth 2 entry)))
  ;;       `(,key
  ;;   (lambda ()
  ;;     (interactive)
  ;;     (let ((window (ace-select-window)))
  ;;       (,func window)))
  ;;   ,(or desc ""))))
  ;;   aw-dispatch-alist)))

  ;; (my/define-ace-window-hydra)

  ;; ACE-WINDOW SHIFT FUNC.
  (defun my/shift-held-p ()
    (and last-input-event
         (memq 'shift (event-modifiers last-input-event))))

  (defun my/should-prompt-for-window-p (buffer-or-name &optional action)
    (let* ((buffer (if (bufferp buffer-or-name)
                       buffer-or-name
                     (get-buffer buffer-or-name)))
           (buf-name (if buffer (buffer-name buffer) buffer-or-name)))
      (and my/ace-window-shift-mode
           (my/shift-held-p)
           (not (minibufferp buffer))
           (not (string-prefix-p " " buf-name))
           ;; (> (length (window-list)) 1)
           (not (string-match-p "\\*\\(Completions\\|Messages\\|Echo Area\\)\\*" buf-name)))))

  (defun my/ace-window-display-buffer (buffer alist)
    (let ((window (aw-select (propertize " Select Window" 'face 'mode-line-highlight))))
      (when window
        (window--display-buffer buffer window 'reuse alist))))

  (defun my/display-buffer-advice (orig-fun buffer-or-name &optional action frame)
    (if (my/should-prompt-for-window-p buffer-or-name action)
        (let* ((buffer (if (bufferp buffer-or-name)
                           buffer-or-name
                         (get-buffer buffer-or-name)))
               (new-action (cons '(my/ace-window-display-buffer)
                                (if (listp action) action (list action)))))
          (funcall orig-fun buffer new-action frame))
      (funcall orig-fun buffer-or-name action frame)))

  (defun my/switch-to-buffer-advice (orig-fun buffer-or-name &optional norecord force-same-window)
    (if (and (my/should-prompt-for-window-p buffer-or-name)
             (not force-same-window))
        (let ((window (aw-select (propertize " Select Window" 'face 'mode-line-highlight))))
          (when window
            (with-selected-window window
              (funcall orig-fun buffer-or-name norecord t))))
      (funcall orig-fun buffer-or-name norecord force-same-window)))

  (define-minor-mode my/ace-window-shift-mode
    "Prompt with ace-window when Shift is held during buffer display."
    :global t
    :lighter " AW-S"
    (if my/ace-window-shift-mode
        (progn
          (advice-add 'display-buffer :around #'my/display-buffer-advice)
          (advice-add 'switch-to-buffer :around #'my/switch-to-buffer-advice))
      (advice-remove 'display-buffer #'my/display-buffer-advice)
      (advice-remove 'switch-to-buffer #'my/switch-to-buffer-advice)))

  (my/ace-window-shift-mode 1)
  :general
  (my/leader-key "w" 'ace-window))
;; (my/leader-key "W" 'my/hydra-ace-window/body)

(use-package eshell
  :config
  ;; TODO improve
  (defun eshell/watchb (interval &rest command-parts)
    "Emulate `watch` in a dedicated buffer. Usage: watchb INTERVAL COMMAND..."
    (let* ((command (string-join command-parts " "))
     (buffer-name (format "*watch: %s*" command))
     (timer nil))
      (unless (and (numberp interval) (> interval 0))
  (error "First argument must be a positive number (seconds)"))

      (pop-to-buffer (get-buffer-create buffer-name))

      (setq timer
      (run-with-timer 0 interval
          (lambda ()
            (when (get-buffer buffer-name)
        (with-current-buffer buffer-name
          (let ((inhibit-read-only t)
          (output (shell-command-to-string command)))
            (erase-buffer)
            (insert output)
            (goto-char (point-min))))))))

      (with-current-buffer buffer-name
  (setq-local watchb-timer timer)
  (add-hook 'kill-buffer-hook #'watchb-kill-timer nil t)
  (read-only-mode 1))

      (message "Watching '%s' in buffer %s..." command buffer-name)))

  (defun watchb-kill-timer ()
    "Kill the timer stored in buffer-local `watchb-timer`."
    (when (and (boundp 'watchb-timer) watchb-timer)
      (cancel-timer watchb-timer)))


  (defun eshell/watch-process (process)
    (switch-to-buffer
     (term-ansi-make-term "test-ansi" "/bin/bash"
        nil "-c" (format "watch %s" process))))

  ;; (push "watch" eshell-visual-commands) TODO says eshell-visual-commands does not exist

  ;; NOTE em-smart
  (require 'em-smart)

  (defun my/eshell-smart-post-command-hook ()
    (unless (string-match-p (format "%s" eshell-last-command-name) "#<function eshell/clear>")
      (evil-normal-state)))

  (add-hook 'eshell-smart-load-hook
      (lambda () (add-hook 'eshell-post-command-hook #'my/eshell-smart-post-command-hook)))

  (add-to-list 'eshell-modules-list 'eshell-smart)
  (setq eshell-where-to-jump 'begin)
  (setq eshell-review-quick-commands nil)
  (setq eshell-smart-space-goes-to-end t)

  ;; NOTE do not indicate empty lines on eshell
  (add-hook 'eshell-mode-hook
      (lambda ()
        (setq-local indicate-empty-lines nil)
        (setq-local global-hl-line-mode
        nil)))

  ;; NOTE make bg slightly darker
  (add-hook 'eshell-mode-hook
      (lambda ()
        (set (make-local-variable 'face-remapping-alist)
       `((default :background ,(my/darken-color (my/get-color-from-palette 'bg-main) 2))))))
  ;; for zenburn theme
  ;; (remove-hook 'eshell-mode-hook
  ;;           (lambda ()
  ;;             (set (make-local-variable 'face-remapping-alist)
  ;;                  `((default :background ,(my/darken-color "#c0c0c0" 3))))))

  ;; NOTE aliases
  (setq my/eshell-aliases
  '((g  . magit)
    (gl . magit-log)
    (d  . dired)
    (o  . find-file)
    (oo . find-file-other-window)
    (l  . (lambda () (eshell/ls '-la)))
    (eshell/clear . eshell/clear-scrollback)))

  (mapc (lambda (alias)
    (defalias (car alias) (cdr alias)))
  my/eshell-aliases)

  ;; NOTE display at the bottom always
  (add-to-list 'display-buffer-alist
         '(".*eshell.*"
     (display-buffer-in-side-window)
     (side . bottom)
     (slot . -1) ;; -1 == L  0 == Mid 1 == R
     (window-height . 0.33) ;; take 2/3 on bottom left
     (preserve-size . (nil . t)) ;; preserve only the height
     (window-parameters
      (no-delete-other-windows . nil))))

  ;; NOTE history
  (setq eshell-history-size 1000)
  (setq eshell-save-history-on-exit t)
  (setq eshell-hist-ignoredups t)

  (setq eshell-banner-message
  (propertize
   (let ((default-directory "~"))
     (shell-command-to-string "figlet -f univers eshell"))
   'face `(:foreground "#fffffff")))

  (defun my/eshell-prompt-positions ()
    "Return a list of (candidate-string . position) for each prompt in the current buffer."
    (let ((positions '()))
      (save-excursion
  (goto-char (point-min))
  (while (re-search-forward eshell-prompt-regexp nil t)
    (let ((prompt-end (point)))
      (let* ((command-start prompt-end)
       (command-end (line-end-position))
       (command (buffer-substring-no-properties command-start command-end))
       (line-number (line-number-at-pos))
       (candidate (format "%d: %s" line-number command)))
        (unless (= (length command) 0)
    (push (cons candidate prompt-end) positions))))))
      (nreverse positions)))

  (defun my/eshell-jump-to-prompt ()
    "Jump to a prompt in eshell by selecting from previous commands."
    (interactive)
    (let* ((prompts (my/eshell-prompt-positions))
     (candidates (mapcar #'car prompts))
     (selection (completing-read "🦘 Jump to prompt: " candidates))
     (position (cdr (assoc selection prompts))))
      (when position
  (goto-char position)
  (eshell-skip-prompt)))))

;; (use-package perspective
;;   :ensure t
;;   :after consult
;;   :init
;;   (persp-mode)
;;   :config
;;   (set-face-attribute 'persp-selected-face nil
;;           :weight 'bold
;;           :slant 'italic
;;           :foreground "#ff6b6b")
;;   (setq persp-sort 'created)
;;   (setq persp-modestring-short t)
;;   (consult-customize persp-consult-source :name "🏡 Here")
;;   (defvar consult--source-external-buffer
;;     `(:name     "🌐 Outside"
;;     :narrow   ?e
;;     :category buffer
;;     :face     consult-buffer
;;     :history  buffer-name-history
;;     :state    ,#'consult--buffer-state
;;     :default  t
;;     :items
;;     ,(lambda ()
;;        (consult--buffer-query
;;         :sort 'visibility
;;         :as #'consult--buffer-pair
;;         :predicate (lambda (buffer)
;;          (not (member buffer (persp-current-buffers)))))))
;;     "Buffer candidate source for `consult-buffer' that lists buffers not in the current perspective.")
;;   (add-to-list 'consult-buffer-sources consult--source-external-buffer)
;;   (add-to-list 'consult-buffer-sources persp-consult-source)
;;   (consult-customize consult--source-buffer :hidden t :default nil)
;;   :general (my/leader-key "s" '(:keymap perspective-map)))

(use-package activities
  :ensure t
  :demand t
  :init
  (activities-mode)
  (activities-tabs-mode)
  :config
  (defvar activities-prefix-map (make-sparse-keymap)
    "Keymap for activities commands.")

  (setq activities-always-persist t)
  (setq activities-name-prefix "")

  ;; NOTE remember previous activity  for alt-tabbing
  (defvar my/activities--mru nil
    "Activity names in most-recently-used order.")

  (defun my/activities--record (activity &rest _)
    (unless activities-saving-p
      (when-let* ((name (activities-activity-name activity)))
        (setq my/activities--mru
              (cons name (delete name my/activities--mru))))))

  (advice-add 'activities--switch :before #'my/activities--record)

  ;; NOTE better activities complt. reading
  (defun my/activities--sort-for-switch (names)
    "Order NAMES by MRU, with the current activity pushed last."
    (let* ((current-name (when-let ((cur (activities-current)))
                           (activities-activity-name cur)))
           (ordered (append (seq-filter (lambda (n) (member n names))
                                        my/activities--mru)
                            (seq-difference names my/activities--mru))))
      (if (and current-name (member current-name ordered))
          (append (remove current-name ordered) (list current-name))
        ordered)))

  (defun my/activities-switch ()
    "Switch to an activity with alt-tab ordering and auto-create.
Previous activity appears first, current last.  Typing a new name
creates a fresh activity."
    (interactive)
    (let* ((names (activities-names))
           (sorted-names (my/activities--sort-for-switch names))
           (default (car sorted-names)))
      (cl-labels
          ((annotation-fn (name)
             (if (activities-activity-active-p
                  (map-elt activities-activities name))
                 (propertize " @" 'face 'bold)
               ""))
           (table-fn (str pred action)
             (if (eq action 'metadata)
                 `(metadata (annotation-function . ,#'annotation-fn)
                            (display-sort-function . ,#'identity))
               (complete-with-action action sorted-names str pred))))
        (let ((name (completing-read
                     (format-prompt "Activity" default)
                     #'table-fn nil nil nil
                     'activities-completing-read-history default)))
          (cond
           ((string-empty-p name) nil)
           ((member name names)
            (my/activities--do-switch name))
           (t
            (activities-new name)
            (funcall my/activities-new-buffer-function)))))))

  (defun my/activities--do-switch (name)
    "Switch to existing activity NAME."
    (let ((activity (alist-get name activities-activities nil nil #'equal)))
      (if (activities-activity-active-p activity)
          (activities-switch activity)
        (activities-resume activity))))

  (define-key activities-prefix-map (kbd "s") #'my/activities-switch)

  ;; NOTE new buffer after creating activity...
  (defvar my/activities-new-buffer-function
    (lambda () (switch-to-buffer "*scratch*")
      (setq-local default-directory (expand-file-name "~/")))
    "Function called after creating a new activity via `my/activities-switch'.")


  ;; NOTE tab bar activity history
  (tab-bar-history-mode 1)
  (define-key activities-prefix-map (kbd "<left>") #'tab-bar-history-back)
  (define-key activities-prefix-map (kbd "<right>") #'tab-bar-history-forward)

  ;; NOTE utilties
  (defun my/activities-switch-or-create (name)
    "Switch to activity NAME, creating it if it doesn't exist."
    (if (member name (activities-names))
        (activities-resume
         (alist-get name activities-activities nil nil #'equal))
      (activities-new name)))

  ;; NOTE remove activities from list after killing; not sure why not default
  (defun my/activities-kill--remove-from-list (activity)
    "Remove ACTIVITY from `activities-activities' after killing."
    (setf activities-activities
          (map-delete activities-activities
                      (if (stringp activity)
                          activity
                        (activities-activity-name activity))))
    (activities--persist))

  (advice-add 'activities-kill :after #'my/activities-kill--remove-from-list)


  ;; NOTE ability to kill activities without deleting its buffers
  (defun my/activities-remove (activity)
    (interactive `(,(completing-read "remove activity: " (activities-names))))
    (my/activities-kill--remove-from-list activity))

  (define-key activities-prefix-map (kbd "n") #'activities-new)
  (define-key activities-prefix-map (kbd "d") #'activities-define)
  (define-key activities-prefix-map (kbd "a") #'activities-resume)
  (define-key activities-prefix-map (kbd "k") #'activities-kill)
  (define-key activities-prefix-map (kbd "q") #'activities-suspend)
  (define-key activities-prefix-map (kbd "g") #'activities-revert)
  (define-key activities-prefix-map (kbd "b") #'activities-switch-buffer)
  (define-key activities-prefix-map (kbd "l") #'activities-list)
  (define-key activities-prefix-map (kbd "r") #'activities-rename)
  (define-key activities-prefix-map (kbd "c") #'my/activities-remove)


  ;; consult integration: activity buffers as a source
  (with-eval-after-load 'consult
    (defvar consult--source-activity-buffer
      `(:name     "activity"
        :narrow   ?a
        :category buffer
        :face     consult-buffer
        :history  buffer-name-history
        :state    ,#'consult--buffer-state
        :default  t
        :items
        ,(lambda ()
           (when (activities-current)
             (let ((bufs (alist-get 'activities-buffer-list
                                    (cdr (tab-bar--current-tab-find)))))
               (consult--buffer-query
                :sort 'visibility
                :as #'consult--buffer-pair
                :predicate (lambda (buffer)
                             (member buffer bufs)))))))
      "Buffer candidate source for `consult-buffer' listing buffers in the current activity.")
    (add-to-list 'consult-buffer-sources 'consult--source-activity-buffer))

  :general (my/leader-key "s" '(:keymap activities-prefix-map)))

(use-package project
  :config
  (setq project-list-file (concat my/home "/.emacs.d.local/projects"))

  (with-eval-after-load 'activities
    (defun my/project-activity-switch ()
      "Switch to or create an activity named after the current project."
      (interactive)
      (require 'activities)
      (let* ((project (project-current t))
             (project-name (project-name project))
             (project-root (project-root project)))
        (my/activities-switch-or-create project-name)
        (dired project-root)))

    (add-to-list 'project-switch-commands
     '(my/project-activity-switch "Activity" ?a)))

  (defun my/project-remember-my-projects ()
    (interactive)
    (dolist (dir
       '())
      (let ((dir (expand-file-name dir)))
  (dolist (subdir (directory-files dir t directory-files-no-dot-files-regexp))
    (when (and (file-directory-p subdir)
         (file-directory-p (expand-file-name ".git" subdir)))
      (project-remember-project (project--find-in-directory subdir)))))))

  (add-hook 'after-init-hook #'my/project-remember-my-projects)

  (defun my/project-clear-all ()
    (interactive)
    (setq project--list nil)
    (when (file-exists-p project-list-file)
      (write-region "" nil project-list-file)))

  ;; NOTE auto-create on `project-switch-project' if it doesn't exist
  (defvar my/projects-base-dir (expand-file-name "~/Documents/")
    "The base directory where new projects will be created.")

  (defun my/project-prompter ()
    "Prompt for a known project or create a new one.
If the input does not match a known project, create a new
directory for it under `my-projects-base-dir', initialize a Git
repository, and return the new project's path."
    (project--ensure-read-project-list)
    (let* ((dir-choice "... (choose a dir)")
     (known-roots (project-known-project-roots))
     (choices (append known-roots (list dir-choice)))
     ;; Use `completing-read` that allows non-matching input.
     (input (completing-read "Select or create project: "
           choices nil nil nil 'project--dir-history)))
      (cond
       ((equal input dir-choice)
  (read-directory-name "Select directory: " default-directory nil t))
       ((member input known-roots)
  input)
       (t
  (let ((new-project-path (expand-file-name input my/projects-base-dir)))
    (if (file-directory-p new-project-path)
        (progn
    (message "Project directory already exists: %s" new-project-path)
    new-project-path)
      (progn
        (make-directory new-project-path t)
        (magit-init new-project-path)
        (message "Created and initialized new project: %s" new-project-path)
        new-project-path)))))))

  (defun my/project-prompter ()
    "Prompt for a project, showing rich completion data.
If the input does not match a known project, create a new
directory for it under `my-projects-base-dir', initialize a Git
repository, and return the new project's path."
    (project--ensure-read-project-list)
    (let* ((dir-choice "... (choose a dir)")
     (choices (project--file-completion-table
         (append (project-known-project-roots) (list dir-choice))))
     (project--dir-history (project-known-project-roots))
     (input (completing-read "Select or create project: " choices nil nil nil
           'project--dir-history)))
      (cond
       ((equal input dir-choice)
  (read-directory-name "Select directory: " default-directory nil t))
       ((member input (project-known-project-roots))
  input)
       ((and (stringp input) (not (string-empty-p input)))
  (let ((new-project-path (expand-file-name input my/projects-base-dir)))
    (if (file-directory-p new-project-path)
        (progn
    (message "Project directory already exists: %s" new-project-path)
    new-project-path)
      (progn
        (make-directory new-project-path t)
        (message "Created and initialized new project: %s" new-project-path)
        new-project-path))))
       (t nil))))


  (setq project-prompter #'my/project-prompter))

(use-package projectile
  :ensure t
  :delight (projectile-mode)
  :init
  (setq projectile-project-search-path '(("~/Documents/" . 1) ("~/org/" . 1)))
  (setq projectile-git-command "git ls-files -zc --exclude-standard --recurse-submodules")
  :config
  (setq projectile-cache-file (concat my/home "/.emacs.d.local/.projectile-cache.eld"))
  (setq projectile-dirconfig-file (concat my/home "/.emacs.d.local/.projectile"))

  (projectile-mode +1)

  (projectile-discover-projects-in-search-path)

  ;; (defadvice projectile-project-root (around ignore-remote first activate)
  ;;   (unless (file-remote-p default-directory) ad-do-it))

  ;; NOTE tramp speedup
  (advice-add 'projectile-project-root :before-while
        (lambda (&optional dir)
    (not (file-remote-p (or dir default-directory)))))

  (setq projectile-mode-line "Projectile")
  :general (my/leader-key "p" '(:keymap project-prefix-map)))

(use-package org-tidy
  :ensure t)

(use-package my/org-dashboard
  :after (org projectile perspective org-tidy)
  :init
  (defun my/open-org-dashboard ()
    "Open the dashboard.org file, or move the existing buffer to the current frame."
    (interactive)
    (let ((dashboard-buffer (get-buffer "dashboard.org")))
      (find-file "~/.emacs.d.local/org/dashboard.org")
      (org-mode)
      (setq-local org-confirm-babel-evaluate nil)
      (setq-local org-indent-mode t)
      (org-toggle-inline-images)
      (org-update-all-dblocks)
      (org-indent-mode)
      (org-tidy-buffer)
      (goto-char (point-min))
      (delete-other-windows)))

  (defun my/org-dashboard-startup-hook ()
    (interactive)
    (progn
      (my/open-org-dashboard)))

  (defun my/open-project-file (path arg)
    "Open a project file from the dashboard link and close its window."
    (let ((original-window (selected-window)))
      (org-link-open-as-file path arg)
      ;; (delete-window original-window)
      ))

  (org-link-set-parameters "project-file"
         :complete 'org-link-complete-file
         :follow 'my/open-project-file
         :face 'my/annotation-cyan)

  (defun my/get-projects (path)
    "Retrieve a list of projects from PATH."
    (seq-filter
     (lambda (project)
       (string-prefix-p path project))
     (project-known-project-roots)))

  (defun org-dblock-write:recent-files (params)
    "Insert a list of recent files."
    (let ((max (or (plist-get params :max) 5)))
      (insert
       (mapconcat
  (lambda (file)
    (format "+ [[project-file:%s][%s]]"
      (expand-file-name file)
      (abbreviate-file-name file)))
  (cl-subseq recentf-list 0 (min max (length recentf-list)))
  "\n"))))

  (defun org-dblock-write:projects (params)
    "Insert a list of projects in path."
    (let* ((path (or (plist-get params :path) "~/Projects/"))
     (max (or (plist-get params :max) 5))
     (projects (my/get-projects path)))
      (insert
       (mapconcat
  (lambda (project)
    (format "+ [[project-file:%s][%s]]"
      (expand-file-name project)
      (file-name-nondirectory (directory-file-name project))))
  (cl-subseq projects 0 (min max (length projects)))
  "\n"))))

  ;; dashboard integration (no longer tied to perspective)
  (define-minor-mode my/org-dashboard-mode
    "Minor mode to add a dashboard in org."
    :global t
    (if my/org-dashboard-mode
        (add-hook 'emacs-startup-hook #'my/org-dashboard-startup-hook)))

  (my/org-dashboard-mode t))

(use-package transient
  :ensure t)

(use-package magit
  :ensure t
  :commands magit-status
  :config
  (setq magit-save-repository-buffers nil)

  ;; NOTE custom header
  (defun my/magit-insert-custom-header ()
    "Insert the optional caterpillar image at the top of the Magit status buffer."
    (magit-insert-section (custom-header)
      (let ((image-path "~/.emacs.d.local/caterpillar.webp"))
        (when (file-exists-p image-path)
          (insert "\n")
          (insert-image (create-image image-path nil nil :height 280 :width 280))
          (insert "\n\n")))))

  (add-hook 'magit-status-sections-hook #'my/magit-insert-custom-header 0)

  ;; NOTE do not copy diff marks when yanking region hunk
  (defun my/magit-copy-diff-region ()
    "Copy diff region without + or - markers."
    (interactive)
    (deactivate-mark)
    (let ((text (buffer-substring-no-properties
     (region-beginning) (region-end))))
      (kill-new (replace-regexp-in-string "^[\\+\\-]" "" text))))

  (general-def :keymaps 'magit-hunk-section-map
    "y" #'my/magit-copy-diff-region
    "C-y" #'magit-copy-section-value)

  (let ((git (executable-find "git")))
    (when git (setq magit-git-executable git)))

  ;; NOTE https://github.com/doomemacs/doomemacs/blob/8b9168de6e6a9cabf13d1c92558e2ef71aa37a72/modules/tools/magit/config.el#L124
  ;; (add-hook 'magit-status-mode-hook
  ;;     (defun +magit-optimize-process-calls-h ()
  ;;       (when-let (path (executable-find magit-git-executable t))
  ;;   (setq-local magit-git-executable path))))

  (setq magit-commit-ask-to-stage nil)

  (add-to-list 'display-buffer-alist
         `((derived-mode . magit-mode)
     (display-buffer-reuse-mode-window
      display-buffer-in-direction)
     (mode magit-mode)
     (window . root)
     (window-width . 0.25)
     (preserve-size . (t . nil))
     (dedicated . t)
     (direction . left)))

  (setq display-buffer-alist (nthcdr 1 display-buffer-alist))

  ;; open all sections by default
  ;; NOTE you might want to use magit-section-show-level-2 instead
  ;; (add-hook 'magit-status-sections-hook 'magit-section-cycle-global)

  ;; NOTE this is pretty much the function defined in vc.el (or something like that) , but changed to
  ;; optionally accept a different branch for the history
  ;; TODO make buffer pop up
  ;; TODO maybe use magit to display diffs
  ;; TODO check if the region covers whole file, if so, just check diff for file
  (defun my/vc-git-region-history (file buffer lfrom lto &optional branch)
    "Insert into BUFFER the history of FILE for lines LFROM to LTO on a specific BRANCH.
If BRANCH is not specified, it defaults to the current branch."
    (let ((branch-name (or branch "HEAD")))
      ;; Determine offsets using git diff
      (with-temp-buffer
  (vc-call-backend 'git 'diff (list file) branch-name nil (current-buffer))
  (goto-char (point-min))
  (let ((last-offset 0)
        (from-offset nil)
        (to-offset nil))
    (while (re-search-forward
      "^@@ -\\([0-9]+\\),\\([0-9]+\\) \\+\\([0-9]+\\),\\([0-9]+\\) @@" nil t)
      (let ((headno (string-to-number (match-string 1)))
      (headcnt (string-to-number (match-string 2)))
      (curno (string-to-number (match-string 3)))
      (curcnt (string-to-number (match-string 4))))
        (cl-assert (equal (- curno headno) last-offset))
        (and (null from-offset) (> curno lfrom)
       (setq from-offset last-offset))
        (and (null to-offset) (> curno lto)
       (setq to-offset last-offset))
        (setq last-offset
        (- (+ curno curcnt) (+ headno headcnt)))))
    (setq lto (- lto (or to-offset last-offset)))
    (setq lfrom (- lfrom (or to-offset last-offset)))))
      ;; Fetch the log for the specified branch and line range
      (vc-git-command buffer 'async nil "log" "-p"
          (format "-L%d,%d:%s" lfrom lto (file-relative-name file))
          branch-name)))

  (defun my/vc-git-region-history-interactive ()
    "Compute arguments and call my/vc-git-region-history."
    (interactive)
    (let* ((file (buffer-file-name))
     (buffer (get-buffer-create "*Git Region History*"))
     (region (if (use-region-p)
           (cons (line-number-at-pos (region-beginning))
           (line-number-at-pos (region-end)))
         (cons (line-number-at-pos (point))
         (line-number-at-pos (point)))))
     (lfrom (car region))
     (lto (cdr region))
     (branches (magit-list-branch-names))
     (branch (completing-read "🌱 Branch: " branches nil t)))
      (my/vc-git-region-history file buffer lfrom lto branch)
      (display-buffer buffer)
      (with-current-buffer buffer (vc-git-region-history-mode))))

  (defun my/open-magit-status ()
    "Open existing magit status buffer for the current project if it exists, otherwise run `magit-status`."
    (interactive)
    (let* ((project-name (projectile-project-name))
     (buffer-name (format "magit: %s" project-name))
     (buffer (get-buffer buffer-name)))
      (if buffer
    (pop-to-buffer buffer)
  (magit-status))))
  :general
  (:keymaps 'magit-hunk-section-map
      "RET" 'magit-diff-visit-file-other-window) ;; open diff in a different window
  (:keymaps 'magit-file-section-map
      "RET" 'magit-diff-visit-file-other-window) ;; open diff in a different window
  (:keymaps 'transient-map
      "<escape>" 'transient-quit-one) ;; close the magit popup with ESC
  (my/leader-key
    "gs" 'my/open-magit-status
    "gd" 'my/vc-git-region-history-interactive))

(use-package consult
  :ensure t
  :demand t
  :after (projectile)
  :bind
  (([remap switch-to-buffer] . consult-buffer)
   ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
   ([remap switch-to-buffer-other-frame] . consult-buffer-other-frame)
   ([remap project-switch-to-buffer] . consult-project-buffer)
   ([remap bookmark-jump] . consult-bookmark)
   ([remap recentf-open] . consult-recent-file)
   ([remap yank-pop] . consult-yank-pop)
   ([remap goto-line] . consult-line-goto)
   ([remap repeat-complex-command] . consult-complex-command)
   ([remap isearch-edit-string] . consult-isearch-history)
   ([remap next-matching-history-element] . consult-history)
   ([remap previous-matching-history-element] . consult-history)
   ([remap imenu] . consult-imenu)
   ([remap Info-search] . consult-info))
  :custom
  (xref-show-xrefs-function 'consult-xref)
  (xref-show-definitions-function 'consult-xref)
  :config
  ;; NOTE make it recurse submodules
  (setq consult-git-grep-args
  "git --no-pager grep --null --color=never --ignore-case --extended-regexp --line-number -I --recurse-submodules")

  (consult-customize consult-source-buffer :name "other")

  ;; disable previews
  (setq consult-preview-key nil)

  ;; projectile integration
  (autoload 'projectile-project-root "projectile")
  (setq consult-project-function (lambda (_) (projectile-project-root)))

  ;; TODO add kubel buffers when in kubel-mode
  (defun my/consult-grep-wrapper (consult-command)
    "General wrapper to call a CONSULT-COMMAND with initial input `#` and the cursor in the middle."
    (minibuffer-with-setup-hook
  (lambda ()
    (backward-char))
      (funcall consult-command nil "##")))

  (defun my/consult-grep ()
    (interactive)
    (my/consult-grep-wrapper 'consult-grep))

  (defun my/consult-git-grep ()
    (interactive)
    (my/consult-grep-wrapper 'consult-git-grep))

  (defun my/consult-line-multi ()
    (interactive)
    (my/consult-grep-wrapper 'consult-line-multi))

  (defun my/consult-ripgrep ()
    (interactive)
    (my/consult-grep-wrapper 'consult-ripgrep))

  (defvar consult-prefix-map
    (let ((map (make-sparse-keymap)))
      (define-key map "b" 'consult-buffer)
      (define-key map "l" 'consult-line)
      (define-key map "f" 'consult-find)
      (define-key map "r" 'consult-recent-file)
      (define-key map "y" 'consult-yank-pop)
      ;; NOTE was 'consult-line-multi but haven't used it much so...
      ;; (define-key map "m" 'my/consult-line-multi)
      (define-key map "m" 'consult-mark)
      (define-key map "g" 'my/consult-git-grep)
      (define-key map "i" 'consult-info)
      (define-key map "p" 'my/eshell-jump-to-prompt)
      map)
    "Keymap for consult commands.")
  :general
  (my/leader-key
    "f" '(:keymap consult-prefix-map)))

(use-package consult-lsp
  :ensure t
  :after consult
  :config
  (defvar-keymap my/consult-lsp-keymap
    :doc "Keymap for consult-lsp commands."
    "l" 'consult-lsp-file-symbols
    "s" 'consult-lsp-symbols
    "d" 'consult-lsp-diagnostics)

  (define-key consult-prefix-map "c" my/consult-lsp-keymap))

(use-package vertico
  :ensure t
  :demand t
  :init
  (vertico-mode)
  ;; (vertico-multiform-mode 1) TOOD says doesnt exist
  :custom
  (vertico-count 13)
  (vertico-resize t)
  (vertico-cycle nil)
  ;; (vertico-grid-separator "       ")
  (vertico-grid-separator "  ---  ")
  (vertico-grid-lookahead 50)
  (vertico-grid-annotate 30)
  (vertico-buffer-display-action '(display-buffer-reuse-window))
  (vertico-multiform-categories
   '((file grid)
     (consult-grep)
     (consult-location)
     (consult-buffer)
     (imenu)
     (library reverse indexed)
     (org-roam-node reverse indexed)
     (t)))
  (vertico-multiform-commands
   '((project-find-file)
     (find-file)
     ("flyspell-correct-*" grid reverse indexed)
     (org-refile grid reverse indexed)
     (consult-buffer indexed)
     (consult-yank-pop indexed)
     (consult-flycheck)
     (consult-lsp-diagnostics)))
  :config
  (vertico-mode t)
  (set-face-attribute 'vertico-group-title nil :slant 'normal)

  ;; Add an emoji indicator to the selected candidate
  ;; (advice-add #'vertico--format-candidate :around
  ;;       (lambda (orig cand prefix suffix index _start)
  ;;   (setq cand (funcall orig cand prefix suffix index _start))
  ;;   (concat
  ;;    (if (= vertico--index index)
  ;;        (propertize " 👉 " 'face 'vertico-current)
  ;;      "  ")
  ;;    cand)))

  ;; Corrected function to prefix group titles with emojis
  (defun my-get-vertico-group-name (title)
    "Return TITLE prefixed with an emoji based on the group name.
If no emoji is associated with TITLE, return TITLE as is."
    (let* ((emoji-mapping '(("variables" . "🔧 ")
          ("functions" . "🔨 ")
          ("commands" . "🛠️ ")
          ("types" . "❗")
          ("file" . "📁 ")
          ("buffer" . "📚 ")
          ("settings" . "⚙️ ")
          ("projects" . "📂 ")
          ("error" . "❗ ")
          ("info" . "🤓 ")
          ("warning" . "⚠️ ")
          ("activity" . "🪟 ")
          ("notes" . "📝 ")))
     (normalized-title (downcase title))
     (emoji (assoc-default 'normalized-title emoji-mapping 'string-equal)))
      (if emoji
    (concat emoji title)
  title)))

  (defface my-vertico-group-title
    '((t :inherit shadow))
    "Face used for the title text of the candidate group headlines."
    :group 'vertico)

  (defun my-vertico--format-group-title (orig-fun title cand)
    "Advice to format group TITLE with emojis using ORIG-FUN."
    (let* ((formatted-title (funcall orig-fun title cand))
     (title-start (string-match "[[:alnum:]]" formatted-title))
     (title-end (string-match "[[:space:]]*$" formatted-title))
     (prefix (substring formatted-title 0 title-start))
     (actual-title (substring formatted-title title-start title-end))
     (suffix (substring formatted-title title-end))
     (emoji-title (my-get-vertico-group-name actual-title)))
      (concat
       prefix
       (propertize emoji-title 'face 'my-vertico-group-title)
       suffix)))

  (advice-add #'vertico--format-group-title :around #'my-vertico--format-group-title)
  :general
  (:keymaps 'vertico-map
      "<tab>" #'vertico-insert
      "<escape>" #'minibuffer-keyboard-quit)
  (:states 'normal :keymaps 'vertico-map
     "<up>" 'vertico-previous
     "<down>" 'vertico-next)
  (my/leader-bracket
    :keymaps 'vertico-map
    "g" 'vertico-previous-group)
  (my/leader-bracket-right
    :keymaps 'vertico-map
    "g" 'vertico-next-group))

(use-package vertico-carousel
  :ensure t
  :after vertico
  :config
  (vertico-carousel-mode 1))

(use-package marginalia
  :ensure t
  :after vertico
  :custom
  (marginalia-max-relative-age 0)
  (marginalia-align 'left)
  :config (marginalia-mode))

(use-package orderless
  :ensure t
  :config
  (setq completion-styles '(orderless partial-completion basic)))

;; don't scan autoloads when completing c-h f / c-h v; ~5x faster to open
(setq help-enable-completion-autoload nil)

(use-package embark
  :ensure t
  :after ace-window
  :bind
  (("M-." . embark-act)
   ("C-;" . embark-dwim)        ;; good alternative: M-.
   ("C-h B" . embark-bindings)) ;; alternative for `describe-bindings'
  :init
  (setq prefix-help-command #'embark-prefix-help-command)
  :config
  (defun ace-window-prefix ()
    "Use `ace-window' to display the buffer of the next command.
The next buffer is the buffer displayed by the next command invoked
immediately after this command (ignoring reading from the minibuffer).
Creates a new window before displaying the buffer.
When `switch-to-buffer-obey-display-actions' is non-nil,
`switch-to-buffer' commands are also supported."
    (interactive)
    (display-buffer-override-next-command
     (lambda (buffer _)
       (let (window type)
   (setq
    window (aw-select (propertize " ACE" 'face 'mode-line-highlight))
    type 'reuse)
   (cons window type)))
     nil "[ace-window]")
    (message "Use `ace-window' to display next command buffer..."))

  (defvar-keymap my/window-prefix-map
    :doc "Keymap for various window-prefix maps"
    :suppress 'nodigits
    "w" #'ace-window-prefix
    "W" #'ace-window-prefix
    "1" #'same-window-prefix
    "2" #'split-window-vertically
    "3" #'split-window-horizontally
    "4" #'other-window-prefix
    "5" #'other-frame-prefix
    "6" #'other-tab-prefix
    "t" #'other-tab-prefix)

  ;; Look up the key in `my/window-prefix-map' and call that function first.
  (cl-defun my/embark--call-prefix-action (&rest rest &key run type &allow-other-keys)
    (when-let ((cmd (keymap-lookup
         my/window-prefix-map
         (key-description (this-command-keys-vector)))))
      (funcall cmd))
    (funcall run :action (embark--default-action type) :type type rest))

  ;; Dummy function, will be overridden by running `embark-around-action-hooks'
  (defun my/embark-set-window () (interactive))

  ;; When running the dummy function, call the prefix action from above
  (setf (alist-get 'my/embark-set-window embark-around-action-hooks)
  '(my/embark--call-prefix-action))

  (map-keymap (lambda (key cmd)
    (keymap-set embark-general-map (key-description (make-vector 1 key))
          #'my/embark-set-window))
        my/window-prefix-map)
  ;; NOTE some functions just for embark
  (defun my/dired-jump-file (file)
    (dired (file-name-directory file)))

  :general (my/leader-key "." 'embark-act)
  (:keymaps 'embark-file-map
      "\\" #'my/dired-jump-file
      "s" #'sudo-edit)
  (:keymaps 'embark-org-src-block-map
      "RET" 'org-edit-special
      "e" 'org-babel-execute-src-block))

(use-package embark-consult
  :ensure t
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(defun my/get-color-from-palette (color-name)
  "Return COLOR-NAME from modus-themes or ef-themes palette if active, else fallback '#000000'."
  (let* ((current-theme (car custom-enabled-themes))
         (theme-name (and current-theme (symbol-name current-theme))))
    (if (and theme-name
             (or (string-prefix-p "modus-" theme-name)
                 (string-prefix-p "ef-" theme-name)))
        (let* ((palette-symbol (intern (format "%s-palette" current-theme)))
               (palette (and (boundp palette-symbol) (symbol-value palette-symbol))))
          (or (cadr (assoc color-name palette)) "#000000"))
      "#000000")))


(defun my/ef-transparent-color (rgb alpha)
  "Blend RGB with the default background color according to ALPHA.
COLOR is a hex string like \"#rrggbb\". ALPHA is a float between 0 and 1."
  (require 'color)
  (let* ((default-bg (face-background 'default nil 'default))
         (bg-rgb (color-name-to-rgb default-bg))
         (new-rgb (cl-mapcar (lambda (c b) (+ (* alpha c) (* (- 1 alpha) b)))
                             rgb bg-rgb)))
    (apply #'color-rgb-to-hex new-rgb)))

(defun my/darken-color (color percent)
  "Darken COLOR by PERCENT."
  (apply #'color-rgb-to-hex
         (mapcar (lambda (x) (* x (- 1 (/ percent 100.0))))
                 (color-name-to-rgb color))))

(defun my/lighten-color (color percent)
  "Lighten COLOR by PERCENT."
  (apply #'color-rgb-to-hex
         (mapcar (lambda (x) (min 1.0 (+ x (/ percent 100.0))))
                 (color-name-to-rgb color))))

;; (use-package color-theme-modern
;;   :ensure t
;;   :config
;;   (load-theme 'anti-zenburn-theme t)
;;   (enable-theme 'anti-zenburn-theme t))




;; NOTE emoji mode
(defun my/get-language-emoji ()
  "Return an emoji based on the current `major-mode`."
  (cond
   ((eq major-mode 'rust-mode) "🦀")
   ((eq major-mode 'pass-mode) "🔐")
   ((eq major-mode 'notmuch-hello-mode) "📬")
   ((eq major-mode 'notmuch-search-mode) "🧐")
   ((eq major-mode 'haskell-cabal-mode) "🐐")
   ((eq major-mode 'haskell-mode) "🐐")
   ((eq major-mode 'listen-mode) "🎵")
   ((eq major-mode 'listen-queue-mode) "🎵")
   ((eq major-mode 'listen-library-mode) "🎵")
   ((eq major-mode 'rustic-compilation-mode) "🦀")
   ((eq major-mode 'rustic-cargo-test-mode) "🦀")
   ((eq major-mode 'rustic-rustfix-mode)"🦀")
   ((eq major-mode 'rustic-mode) "🦀")
   ((eq major-mode 'comint-mode) "🤖")
   ((eq major-mode 'mcp-hub-mode) "🤖")
   ((eq major-mode 'eww-mode) "🌎")
   ((eq major-mode 'sql-mode) "🧩")
   ((eq major-mode 'sbt-mode) "🧩")
   ((eq major-mode 'helmel-mode) "🧩")
   ((eq major-mode 'embark-collect-mode) "🚢")
   ((eq major-mode 'gptel-mode) "🤖")
   ((eq major-mode 'agent-shell-mode) "🤖")
   ((eq major-mode 'aider-mode) "🤖")
   ((eq major-mode 'aidermacs-comint-mode) "🤖")
   ((eq major-mode 'gptel-context) "🤖")
   ((eq major-mode 'authinfo-mode) "🤫")
   ((eq major-mode 'epa-info-mode) "🤫")
   ((eq major-mode 'lua-mode) "🌔")
   ((eq major-mode 'rust-ts-mode) "🦀")
   ((eq major-mode 'terraform-mode) "🌍")
   ((eq major-mode 'slack-mode) "🌍")
   ((eq major-mode 'c++-ts-mode) "👨‍💻")
   ((eq major-mode 'json-ts-mode) "📜")
   ((eq major-mode 'yaml-ts-mode) "📜")
   ((eq major-mode 'messages-buffer-mode) "📬")
   ((eq major-mode 'dashboard-mode) "🏡")
   ((eq major-mode 'emacs-lisp-mode) "🌀")
   ((eq major-mode 'lisp-mode) "🌀")
   ((eq major-mode 'sly-mrepl-mode) "🌀")
   ((eq major-mode 'lisp-data-mode) "🌀")
   ((eq major-mode 'python-mode) "🐍")
   ((eq major-mode 'python-ts-mode) "🐍")
   ((eq major-mode 'javascript-mode) "👨‍💻")
   ((eq major-mode 'typescript-ts-mode) "👨‍💻")
   ((eq major-mode 'js-ts-mode) "👨‍💻")
   ((eq major-mode 'org-mode) "✍️")
   ((eq major-mode 'org-agenda-mode) "🗓️")
   ((eq major-mode 'markdown-mode) "✍️")
   ((eq major-mode 'go-mode) "🐹")
   ((eq major-mode 'java-mode) "☕️")
   ((eq major-mode 'html-mode) "🌐")
   ((eq major-mode 'scala-mode) "🧵")
   ((eq major-mode 'scala-ts-mode) "🧵")
   ((eq major-mode 'nix-mode) "📦")
   ((eq major-mode 'npm-mode) "📦")
   ((eq major-mode 'package-menu-mode) "📦")
   ((eq major-mode 'archive-mode ) "📦")
   ((eq major-mode 'nix-ts-mode) "📦")
   ((eq major-mode 'debugger-mode) "🕵️")
   ((eq major-mode 'sly-db-mode) "🕵️")
   ((eq major-mode 'ejc-result-mode) "🕵️")
   ((eq major-mode 'profiler-report-mode) "🕵️")
   ((eq major-mode 'vc-git-region-history-mode) "🕵️")
   ((eq major-mode 'magit-revision-mode) "🕵️")
   ((eq major-mode 'magit-log-mode) "🕵️")
   ((eq major-mode 'magit-diff-mode) "🕵️")
   ((eq major-mode 'diff-mode) "🕵️")
   ((eq major-mode 'magit-stashes-mode) "📬")
   ((eq major-mode 'occur-mode) "🕵️")
   ((eq major-mode 'Info-mode) "👨‍🎓")
   ((eq major-mode 'magit-status-mode) "🐙")
   ((eq major-mode 'help-mode) "🆘")
   ((eq major-mode 'lsp-help-mode) "🆘")
   ((eq major-mode 'dired-mode) "👀")
   ((eq major-mode 'eshell-mode) "🐚")
   ((eq major-mode 'shell-mode) "🐚")
   ((eq major-mode 'sh-mode) "🐚")
   ((eq major-mode 'eat-mode) "🐚")
   ((eq major-mode 'vterm-mode) "🐚")
   ((eq major-mode 'ghostel-mode) "🐚")
   ((eq major-mode 'Man-mode) "‍👨🏻‍🎓")
   ((eq major-mode 'grep-mode) "‍🧐")
   ((eq major-mode 'proced-mode) "‍🧐")
   ((eq major-mode 'dockerfile-ts-mode) "‍🐳")
   ((eq major-mode 'docker-image-mode) "‍🐳")
   ((eq major-mode 'docker-volume-mode) "‍🐳")
   ((eq major-mode 'docker-network-mode) "‍🐳")
   ((eq major-mode 'docker-container-mode) "‍🐳")
   ((eq major-mode 'docker-context-mode) "‍🐳")
   ((eq major-mode 'Custom-mode) "‍👨‍🔬")
   ((eq major-mode 'kubel-mode) "‍👨‍🔬")
   ((eq major-mode 'compilation-mode) "‍👨‍🔬")
   ((eq major-mode 'kubel-yaml-editing-mode) "‍👨‍🔬")
   ((eq major-mode 'special-mode) "‍🤓")
   (t "📄")))

(defface my/mode-line-emoji '((t :family "Noto Color Emoji"))
  "Emoji font for the mode line.")

(defun my/setup-mode-line-emoji-font (frame)
  "Keep FRAME's ordinary symbol-font overrides out of the mode-line emoji."
  (when (display-graphic-p frame)
    (with-selected-frame frame
      (let ((fontset "fontset-mode_line_emoji"))
        (unless (query-fontset fontset)
          (let ((base (face-font 'mode-line)))
            (create-fontset-from-ascii-font base base "mode_line_emoji"))
          (set-fontset-font fontset 'emoji (font-spec :family "Noto Color Emoji")))
        (set-face-attribute 'my/mode-line-emoji frame :fontset fontset)))))

(add-hook 'after-make-frame-functions #'my/setup-mode-line-emoji-font)
(mapc #'my/setup-mode-line-emoji-font (frame-list))

(defun my/mode-line-emoji ()
  "Display the mode's emoji using the native font and the mode-line baseline."
  (let ((emoji (string-remove-prefix "\u200d" (my/get-language-emoji))))
    (concat " " (if (display-graphic-p)
                    (propertize emoji 'face 'my/mode-line-emoji 'display '(raise 0.1))
                  emoji))))

(define-minor-mode my/emoji-mode
  "Minor mode to show emojis based on the current `major-mode` in the mode line."
  :init-value nil
  :global t
  (force-mode-line-update t))

(my/emoji-mode 1)

(use-package eat
  :ensure t
  :config
  (add-hook 'eshell-first-time-mode-hook #'eat-eshell-mode)
  (add-hook 'eshell-first-time-mode-hook #'eat-eshell-visual-command-mode)

  (defun my/setup-eat-buffer ()
    (interactive)
    ;; disable line highlighting
    (setq-local hl-line-mode nil)
    ;; remove fringes
    (set-window-fringes nil 0 0)
    ;; optional: set cursor to a block
    (setq-local cursor-type 'box)
    ;; optional: disable line numbers if enabled
    (when (bound-and-true-p display-line-numbers-mode)
      (display-line-numbers-mode -1)))

  (add-hook 'eat-mode-hook 'my/setup-eat-buffer))

;; TODO tweak colors to match theme's
(use-package kubel
  :ensure t
  :after (consult activities)
  :bind ("C-c k" . kubel)
  :config
  ;; NOTE maybe this will stop the annoying asking?
  (setq kubel-kill-buffer-query nil)

  ;; NOTE add kubel stuff to consult
  (defun my/kubel-buffer-display-name (buffer)
    "Return a tidied display name for a kubel buffer."
    (let ((name (buffer-name buffer)))
      (cond
       ((string-match "^\\*kubel:\\([^:]*\\):\\([^:]*\\):\\([^:]*\\)\\*" name)
  (format "%s/%s/%s" (match-string 1 name) (match-string 2 name) (match-string 3 name)))
       ((string-match "^\\*kubel-resource:\\([^:]*\\):\\([^:]*\\):.*\\([^_]*\\)_[^_]*\\*" name)
  (format "%s/%s/%s-logs" (match-string 1 name) (match-string 2 name) (match-string 3 name)))
       ((string-match "^\\*kubel - logs - \\([^ ]*\\) - .*\\*" name)
  (format "%s-logs" (match-string 1 name)))
       (t name))))

  ;; Custom :as function for display
  (defun my/kubel-buffer-as (buffer)
    "Return a cons cell of (display-name . buffer) for kubel buffers."
    (cons (my/kubel-buffer-display-name buffer) buffer))

  ;; Define the kubel buffer source
  ;; (defvar consult--source-kubel-buffer
  ;;   `(:name     "🧑‍🔬 Kubernetes"
  ;;               :narrow   ?k
  ;;               :category buffer
  ;;               :face     consult-buffer
  ;;               :history  buffer-name-history
  ;;               :state    ,#'consult--buffer-state
  ;;               :default  t
  ;;               :items
  ;;               ,(lambda ()
  ;;                  (consult--buffer-query
  ;;                   :sort 'visibility
  ;;                   :as #'my/kubel-buffer-as
  ;;                   :exclude nil
  ;;                   :predicate (lambda (buffer)
  ;;                                (and (string-prefix-p "*kubel" (buffer-name buffer))
  ;;                                     (member buffer (persp-current-buffers)))))))
  ;;   "Buffer candidate source for `consult-buffer' that lists kubel buffers.")

  ;; ;; Register the source
  ;; (add-to-list 'consult-buffer-sources consult--source-kubel-buffer)

  ;; ;; Exclude kubel buffers from the default source
  ;; (setq consult-buffer-filter '("^\\*kubel"))

  ;; NOTE find a better, automatic way to do this
  (defun my/reset-kube-config-path ()
    (interactive)
    (kubel-set-kubectl-config-file "~/.kube/config"))

  ;; NOTE support diff kube configs (especially useful in nix shells)
  (setq kubel-env-variables (list "KUBECONFIG" "AWS_ACCESS_KEY_ID" "AWS_SECRET_ACCESS_KEY"))

  ;; NOTE this doesn't seem to be working very well, deleting the buffer as soon as it pops up is better
  ;; but leaving it just because
  (add-to-list 'display-buffer-alist
         '("\\*kubel stderr\\*"
     (display-buffer-no-window)))

  (defun my/close-kubel-stderr-window ()
    "Close the window displaying *kubel stderr* if it exists."
    (-when-let* ((buf (get-buffer "*kubel stderr*"))
     (win (get-buffer-window buf)))
      (delete-window win)))

  (add-hook 'post-command-hook 'my/close-kubel-stderr-window)

  (kubel-setup-tramp)
  )

(use-package kubel-evil
  :ensure t
  :after (kubel evil)
  :hook (kubel-mode . kubel-evil-mode)
  :init
  (define-minor-mode kubel-evil-mode
    "Brings evil keybindings to kubel."
    :lighter " kubel-evil"
    :keymap (make-sparse-keymap))

  (general-define-key
   :states '(normal visual motion emacs)
   :keymaps 'kubel-evil-mode-map
   [escape] #'evil-motion-state
   "RET" #'kubel-get-resource-details
   "K" #'kubel-set-kubectl-config-file
   "C" #'kubel-set-context
   "n" #'kubel-set-namespace
   "g" #'kubel-refresh
   "?" #'kubel-help-popup
   "F" #'kubel-set-output-format
   "R" #'kubel-set-resource
   "d" #'kubel-delete-popup
   "f" #'kubel-set-filter
   "r" #'kubel-rollout-history
   "E" #'kubel-quick-edit
   "M-n" #'kubel-jump-to-next-highlight
   "M-p" #'kubel-jump-to-previous-highlight
   "$" #'kubel-show-process-buffer
   "p" #'kubel-port-forward-pod
   "l" #'kubel-log-popup
   "c" #'kubel-copy-popup
   "e" #'kubel-exec-popup
   "a" #'kubel-jab-deployment
   "S" #'kubel-scale-replicas
   "u" #'kubel-unmark-item
   "M" #'kubel-mark-all
   "U" #'kubel-unmark-all))

(use-package lsp-mode
  :ensure t
  :commands (lsp lsp-deferred)
  :custom
  (lsp-completion-provider :none)
  :init
  (defun my/orderless-dispatch-flex-first (_pattern index _total)
    (and (eq index 0) 'orderless-flex))

  (defun my/lsp-mode-setup-completion ()
    (setf (alist-get 'styles (alist-get 'lsp-capf completion-category-defaults))
    '(orderless))
    (add-hook 'orderless-style-dispatchers #'my/orderless-dispatch-flex-first nil 'local)
    (setq-local completion-at-point-functions (list (cape-capf-buster #'lsp-completion-at-point))))
  :hook (nix-ts-mode . lsp-deferred)
  (typescript-ts-mode . lsp-deferred)
  (js-ts-mode . lsp-deferred)
  (typescript-ts-mode . lsp-deferred)
  (dockerfile-ts-mode . lsp-deferred)
  (rust-ts-mode . lsp-deferred)
  (rust-mode . lsp-deferred)
  (scala-mode . lsp-deferred)
  (scala-ts-mode . lsp-deferred)
  (rustic-mode . lsp-deferred)
  (c++-ts-mode . lsp-deferred)
  (sql-mode . lsp-deferred)
  (lua-mode . lsp-deferred)
  (haskell-mode . lsp-deferred)
  (terraform-mode . lsp-deferred)
  (lsp-completion-mode . my/lsp-mode-setup-completion)
  :config
  ;; NOTE terraform support
  (add-to-list 'lsp-language-id-configuration '(terraform-mode . "terraform"))

  ;; (lsp-register-client
  ;;  (make-lsp-client :new-connection (lsp-stdio-connection '("terraform-ls" "-enable-log-file"))
  ;;      :major-modes '(terraform-mode)
  ;;      :server-id 'terraform-ls))

  ;; NOTE support for vtsls
  (defgroup lsp-vtsls nil
    "LSP wrapper for typescript extension of vscode."
    :group 'lsp-mode
    :link '(url-link "https://github.com/yioneko/vtsls"))

  (defcustom lsp-clients-vtsls-server "vtsls"
    "The vtsls executable to use.
Leave as just the executable name to use the default behavior of
finding the executable with variable `exec-path'."
    :group 'lsp-vtsls
    :risky t
    :type 'file
    :package-version '(lsp-mode . "8.0.0"))

  (defcustom lsp-clients-vtsls-server-args '("--stdio")
    "Extra arguments for starting the vtsls language server."
    :group 'lsp-vtsls
    :risky t
    :type '(repeat string)
    :package-version '(lsp-mode . "8.0.0"))

  ;; (lsp-register-client
  ;;  (make-lsp-client :new-connection (lsp-stdio-connection (lambda ()
  ;;                (cons lsp-clients-vtsls-server
  ;;                lsp-clients-vtsls-server-args)))
  ;;      :activation-fn #'lsp-typescript-javascript-tsx-jsx-activate-p
  ;;      :priority -1
  ;;      :completion-in-comments? t
  ;;      :server-id 'vtsls))

  ;; NOTE remove lenses
  (setq lsp-lens-mode nil)
  (setq lsp-headerline-breadcrumb-enable t)
  (setq lsp-ui-doc-enable nil)
  (setq lsp-modeline-diagnostics-enable nil)
  (setq lsp-modeline-code-actions-enable nil)

  ;; NOTE lsp inlay hints
  (lsp-inlay-hints-mode)
  (setq lsp-inlay-hint-enable t)

  ;; NOTE some clients (mostly for TRAMP)
  ;; (lsp-register-client
  ;;  (make-lsp-client :new-connection (lsp-tramp-connection (list "typescript-language-server" "--stdio"))
  ;;      :major-modes '(typescript-mode)
  ;;      :remote? t
        ;; :server-id 'ts-ls))

  ;; NOTE keybindings
  (defvar-keymap my/lsp-prefix-map
    :doc "Keymap for various LSP maps"
    :suppress 'nodigits
    "d" #'lsp-find-definition
    "r" #'lsp-find-references
    "i" #'lsp-find-implementation
    "t" #'lsp-find-type-definition
    "?" #'lsp-describe-thing-at-point
    "." #'lsp-execute-code-action
    "D" #'lsp-find-declaration)

  (defun lsp-booster--advice-json-parse (old-fn &rest args)
    "Try to parse bytecode instead of json."
    (or
     (when (equal (following-char) ?#)
       (let ((bytecode (read (current-buffer))))
   (when (byte-code-function-p bytecode)
     (funcall bytecode))))
     (apply old-fn args)))
  (advice-add (if (progn (require 'json)
       (fboundp 'json-parse-buffer))
      'json-parse-buffer
    'json-read)
        :around
        #'lsp-booster--advice-json-parse)

  (defun lsp-booster--advice-final-command (old-fn cmd &optional test?)
    "Prepend emacs-lsp-booster command to lsp CMD."
    (let ((orig-result (funcall old-fn cmd test?)))
      (if (and (not test?)                             ;; for check lsp-server-present?
         (not (file-remote-p default-directory)) ;; see lsp-resolve-final-command, it would add extra shell wrapper
         lsp-use-plists
         (not (functionp 'json-rpc-connection))  ;; native json-rpc
         (executable-find "emacs-lsp-booster"))
    (progn
      (when-let ((command-from-exec-path (executable-find (car orig-result))))  ;; resolve command from exec-path (in case not found in $PATH)
        (setcar orig-result command-from-exec-path))
      (message "Using emacs-lsp-booster for %s!" orig-result)
      (cons "emacs-lsp-booster" orig-result))
  orig-result)))

  (advice-add 'lsp-resolve-final-command :around #'lsp-booster--advice-final-command)
  :general
  (my/leader-key "c" '(:keymap my/lsp-prefix-map)))

(use-package lsp-ui
  :ensure t
  :commands lsp-ui-mode
  :config
  (setq lsp-ui-sideline-enable t)

  (setq lsp-ui-sideline-delay 0.1)
  (lsp-ui-sideline-mode t))

(use-package corfu
  :ensure t
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-separator ?\s)
  (corfu-quit-at-boundary t)
  (corfu-quit-no-match t)
  (corfu-preview-current t)
  (corfu-preselect 'prompt)
  (corfu-on-exact-match nil)
  (corfu-scroll-margin 5)
  :hook ((prog-mode . corfu-mode)
   (shell-mode . corfu-mode)
   (eshell-mode . corfu-mode)
   (org-mode . corfu-mode))
  :config
  (corfu-popupinfo-mode t)
  (setq corfu-popupinfo-delay nil)

  (setq corfu-auto-delay 0.2)
  (setq corfu-auto-prefix 1)

  (setopt tab-always-indent 'ensure)

  ;; NOTE eshell stuff
  (add-hook 'eshell-mode-hook
      (lambda ()
        (setq-local corfu-auto nil)
        (corfu-mode)))

  (global-corfu-mode))

(use-package recentf
  :config
  (setq recentf-max-saved-items 60)
  (recentf-mode 1)
  (setq recentf-save-file "~/.emacs.d.local/recentf")
  )

(use-package ob-nix
  :ensure t)

(use-package org-nix-shell
  :ensure t
  :hook (org-mode . org-nix-shell-mode))

;;(use-package evil-org
 ;; :ensure t
  ;;:after org
 ;; :hook (org-mode . (lambda () evil-org-mode))
 ;; :config
 ;; (require 'evil-org-agenda)
  ;;(evil-org-agenda-set-keys))

(use-package docker
  :ensure t
  :bind ("C-c d" . docker))

(use-package pulsar
  :ensure t
  :custom ((pulsar-pulse-functions
      '(recenter-top-bottom
        move-to-window-line-top-bottom
        reposition-window
        bookmark-jump
        other-window
        delete-window
        delete-other-windows
        forward-page
        backward-page
        scroll-up-command
        scroll-down-command
        windmove-right
        windmove-left
        windmove-up
        windmove-down
        windmove-swap-states-right
        windmove-swap-states-left
        windmove-swap-states-up
        windmove-swap-states-down
        tab-new
        tab-close
        tab-next
        org-next-visible-heading
        org-previous-visible-heading
        org-forward-heading-same-level
        org-backward-heading-same-level
        outline-backward-same-level
        outline-forward-same-level
        outline-next-visible-heading
        outline-previous-visible-heading
        outline-up-heading
        switch-to-buffer
        ace-window
        evil-goto-first-line
        evil-goto-line)))
  :config
  ;; consult integration
  (setq consult-after-jump-hook nil)

  (dolist (fn '(pulsar-recenter-top pulsar-reveal-entry))
    (add-hook 'consult-after-jump-hook fn))

  (setq pulsar-face 'pulsar-generic)

  (defun my-pulsar-evil-move-advice (orig-fn &rest args)
    "Call pulsar-pulse-line if count is greater than 1 in evil move commands."
    (let ((count (or (car args) 1)))
      (apply orig-fn args)
      (when (> count 1)
  (pulsar-pulse-line))))

  (advice-add 'evil-previous-line :around #'my-pulsar-evil-move-advice)
  (advice-add 'evil-next-line :around #'my-pulsar-evil-move-advice)

  ;; NOTE use from modus theme
  (set-face-attribute 'pulse-highlight-start-face nil
          :background "#73acac")

  (pulsar-global-mode t))

(use-package password-store
  :ensure t)

(use-package password-store-otp
  :ensure t)

(use-package pass
  :ensure t)

(use-package breadcrumb
  :ensure t
  ;; :hook (org-mode . breadcrumb-local-mode)
  )

(use-package lsp-metals
  :ensure t)

(use-package dired-git
  :ensure t
  :delight dired-git-mode
  :config)
;; (add-hook 'dired-mode-hook 'dired-git-mode))

(use-package notmuch
  :ensure t
  :commands notmuch-hello
  :bind (("C-c m" . notmuch-hello))
  :config

  (setq send-mail-function 'smtpmail-send-it)
  (setq smtpmail-smtp-user nil)
  (setq sendmail-program (executable-find "msmtp"))
  (setq message-send-mail-function 'message-send-mail-with-sendmail)

  (setq mml-secure-openpgp-signers '(""))
  (setq mm-sign-option nil)

  (defun my/dynamic-gpg-signature ()
    (let* ((attachment "<#part type=\"application/pgp-keys\" filename=\"~/.gnupg/pubkey.asc\" disposition=attachment description=pubkey>\n<#/part>"))
      (concat "\n" attachment "\n")))

  (setq message-signature 'my/dynamic-gpg-signature
  message-signature-separator "^-- $"
  message-signature-insert-empty-line t))

(use-package dired
  :init
  ;; NOTE makes dired reuse buffers
  (setq dired-kill-when-opening-new-dired-buffer t)

  (add-hook 'dired-mode-hook (lambda () (dired-hide-details-mode t)))

  (setq insert-directory-program (executable-find "gls") dired-use-ls-dired t)
  (setq dired-listing-switches "-alh --group-directories-first")

  (defun my/dired-copy-symlink-contents (&optional arg)
    "Copy contents of marked or next ARG symlinks to new files."
    (interactive "P")
    (let* ((files (dired-get-marked-files nil arg))
     (target-dir (read-directory-name "Copy to directory: ")))
      (dolist (file files)
  (when (file-symlink-p file)
    (let ((real-file (file-chase-links file))
    (new-file (expand-file-name
         (file-name-nondirectory file)
         target-dir)))
      (copy-file real-file new-file t)
      (set-file-modes new-file #o644))))))

  )

(use-package flycheck
  :ensure t
  :hook (after-init . global-flycheck-mode)
  :init
  (setq flycheck-fringe-error-bitmap 'flycheck-fringe-bitmap-continuation)
  (setq flycheck-fringe-warning-bitmap 'flycheck-fringe-bitmap-continuation)
  (setq flycheck-fringe-info-bitmap 'flycheck-fringe-bitmap-continuation)
  (setq flycheck-fringe-bitmap-double-arrow 'flycheck-fringe-bitmap-continuation)
  (setq flycheck-fringe-bitmap-double-left-arrow 'flycheck-fringe-bitmap-continuation)
  (setq flycheck-fringe-bitmap-double-arrow-hi-res 'flycheck-fringe-bitmap-continuation)
  (setq flycheck-fringe-bitmap-double-left-arrow-hi-res 'flycheck-fringe-bitmap-continuation)
  :config
  ;; Custom Flycheck status indicators
  ;; (defcustom flycheck-status-emoji-indicator-running "😔" "Running status." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-finished-ok "😌" "No errors." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-finished-error "😱" "Errors found." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-finished-warning "😟" "Warnings found." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-finished-info "💁" "Info messages." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-not-checked "😐" "Not checked." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-no-checker "😶" "No checker." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-errored "😵" "Errored." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-interrupted "😲" "Interrupted." :type 'string)
  ;; (defcustom flycheck-status-emoji-indicator-suspicious "😒" "Suspicious result." :type 'string)

  ;; (defun flycheck-status-emoji--check (string)
  ;;   "Check if STRING is displayable."
  ;;   (if (and (= (length string) 1)
  ;;            (char-displayable-p (string-to-char string)))
  ;;       string
  ;;     (throw 'flycheck-status-emoji--not-displayable nil)))

  ;; (defun flycheck-status-emoji-get-status-emoji (status error-counts)
  ;;   "Get the appropriate emoji for STATUS and ERROR-COUNTS."
  ;;   (cond
  ;;    ((eq status 'finished)
  ;;     (cond
  ;;      ((> (or (alist-get 'error error-counts) 0) 0)
  ;;       flycheck-status-emoji-indicator-finished-error)
  ;;      ((> (or (alist-get 'warning error-counts) 0) 0)
  ;;       flycheck-status-emoji-indicator-finished-warning)
  ;;      ((> (or (alist-get 'info error-counts) 0) 0)
  ;;       flycheck-status-emoji-indicator-finished-info)
  ;;      (t flycheck-status-emoji-indicator-finished-ok)))
  ;;    ((eq status 'running) flycheck-status-emoji-indicator-running)
  ;;    ((eq status 'errored) flycheck-status-emoji-indicator-errored)
  ;;    ((eq status 'interrupted) flycheck-status-emoji-indicator-interrupted)
  ;;    ((eq status 'suspicious) flycheck-status-emoji-indicator-suspicious)
  ;;    ((eq status 'not-checked) flycheck-status-emoji-indicator-not-checked)
  ;;    ((eq status 'no-checker) flycheck-status-emoji-indicator-no-checker)
  ;;    (t flycheck-status-emoji-indicator-not-checked)))

  ;; (defun flycheck-status-emoji-mode-line-text (&optional status)
  ;;   "Get emoji for STATUS for mode line."
  ;;   (or (catch 'flycheck-status-emoji--not-displayable
  ;;         (let* ((status (or status flycheck-last-status-change))
  ;;                (error-counts (when (eq status 'finished)
  ;;                                (flycheck-count-errors flycheck-current-errors)))
  ;;                (emoji (flycheck-status-emoji-get-status-emoji status error-counts)))
  ;;           (list " " (concat "" (flycheck-status-emoji--check emoji) ""))))
  ;;       (flycheck-mode-line-status-text status)))

  ;; (define-minor-mode flycheck-status-emoji-mode
  ;;   "Toggle Flycheck status emoji mode."
  ;;   :global t
  ;;   (if flycheck-status-emoji-mode
  ;;       (setq flycheck-mode-line '(:eval (flycheck-status-emoji-mode-line-text)))
  ;;     (setq flycheck-mode-line (default-value 'flycheck-mode-line)))
  ;;   (force-mode-line-update t))

  ;; (flycheck-status-emoji-mode 1)

  ;; NOTE fringe bitmap colors
  (set-face-attribute 'flycheck-fringe-error nil
          :foreground (face-foreground 'error) :background 'unspecified :inherit nil)
  (set-face-attribute 'flycheck-fringe-warning nil
          :foreground (face-foreground 'warning) :background 'unspecified :inherit nil)
  (set-face-attribute 'flycheck-fringe-info nil
          :foreground (face-foreground 'success) :background 'unspecified :inherit nil)

  ;; NOTE we need this to make flycheck update margins and fringes
  (flycheck-redefine-standard-error-levels
   nil 'flycheck-fringe-bitmap-continuation)

  ;; NOTE delay
  ;; (setq flycheck-idle-change-delay .3)
  ;; (setq flycheck-display-errors-delay .3)
  ;; (setq flycheck-idle-buffer-switch-delay .3)
  :general
  (my/leader-bracket "e" 'flycheck-next-error)
  (my/leader-bracket-right "e" 'flycheck-previous-error))

(use-package cape
  :ensure t
  :bind ("C-c p" . cape-prefix-map)
  :init
  ;; (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block)
  (add-hook 'completion-at-point-functions #'cape-history)
  (add-hook 'completion-at-point-functions #'cape-emoji))

(use-package evil-nerd-commenter
  :ensure t
  :after evil
  :commands (evilnc-comment-operator evilnc-copy-and-comment-operator)
  :general
  (general-nmap
    "gc" 'evilnc-comment-operator
    "gC" 'evilnc-copy-and-comment-operator))

(use-package consult-flycheck
  :ensure t
  :after consult
  :general
  (:keymaps 'consult-prefix-map "e" 'consult-flycheck))

;; (use-package treesit-jump
;;   :ensure t
;;   :general
;;   (general-nmap "S" 'treesit-jump-select)
;;   :config
;;   (add-to-list 'treesit-jump-queries-extra-alist
;;          (cons 'nix-ts-mode '("(attrset_expression) @object.outer"))))

(use-package avy
  :ensure t
  :config
  :general
  (general-nmap "s" 'evil-avy-goto-char-2))

(use-package magit-todos
  :ensure t
  :after magit
  :config (magit-todos-mode 1))

(use-package envrc
  :ensure t
  :hook (after-init . envrc-global-mode)
  :config
  (setq envrc-on-lighter '("envrc"))
  (setq envrc-error-lighter '("envrc'nt"))
  (setq envrc-none-lighter '(""))

  (defun my/mode-line-envrc ()
    "Use darker envrc status colors on the selected window's grey mode line."
    (let* ((lighter (envrc--lighter))
           (background (and (mode-line-window-selected-p)
                            (color-name-to-rgb (face-attribute 'mode-line-active :background nil t)))))
      (if (and background (not (color-dark-p background)))
          (cl-sublis '((envrc-mode-line-on-face     (:foreground "#145020") envrc-mode-line-on-face)
                       (envrc-mode-line-denied-face (:foreground "#614700") envrc-mode-line-denied-face)
                       (envrc-mode-line-error-face  (:foreground "#801d28") envrc-mode-line-error-face)
                       (envrc-mode-line-none-face   (:foreground "#414141") envrc-mode-line-none-face))
                     lighter)
        lighter)))

  (setq-default mode-line-format
                '((:eval (my/mode-line-activity-name))
                  (:propertize "%b" face bold)
                  (my/emoji-mode (:eval (my/mode-line-emoji)))
                  " "
                  (:eval (my/mode-line-modified))
                  mode-line-format-right-align
                  " "
                  (:eval (my/mode-line-envrc))
                  " "
                  "%l,%c"
                  (:eval (my/mode-line-vc))
                  " " mode-name
                  " ")))

(use-package company
  :ensure t)

(use-package nix-mode
  :ensure t)

(use-package terraform-mode
  :ensure t
  :custom (terraform-indent-level 2)
  :config)

;; NOTE vi-tilde
  (setq-default indicate-empty-lines t)

  (progn
    (define-fringe-bitmap 'tilde [0 0 0 113 219 142 0 0] nil nil 'center)
    (setcdr (assq 'empty-line fringe-indicator-alist) 'tilde))

  (set-fringe-bitmap-face 'tilde 'font-lock-comment-face)

;; NOTE remove minibuffer fringe
  (defun remove-fringe-in-minibuffer ()
    "Remove fringe in the minibuffer and echo area."
    (set-window-fringes (minibuffer-window) 0 0))

  (set-window-fringes (minibuffer-window) 0 0)
  (add-hook 'minibuffer-exit-hook 'remove-fringe-in-minibuffer)
  (add-hook 'minibuffer-setup-hook 'remove-fringe-in-minibuffer)

(use-package org
  :after (general)
  :init
  (add-hook 'org-mode-hook #'org-indent-mode)
  (add-hook 'org-mode-hook #'visual-line-mode)
  (add-hook 'org-mode-hook #'hl-todo-mode)
  :config
  ;; NOTE fixes underscore formatting bs
  (setq org-pretty-entities-include-sub-superscripts nil)

  ;; NOTE fonts
  (set-face-attribute 'default nil :font "Ricty Diminished with Fira Code" :height 155)

  (setq org-default-notes-file "~/.emacs.d.local/org")

  ;; NOTE don't refile files with :no-refile: tag
  (defun my/org-refile-filter ()
    "Exclude org refile targets that have specific tags."
    (let ((tags (org-get-tags)))
      (not (or (member "no-refile" tags)))))

  (setq org-refile-targets '(
                             (org-agenda-files :maxlevel . 1)))

  (general-nmap "C-<tab>" 'org-cycle-global)

  (setq org-todo-keywords '((sequence
                             "TODO(t!)"
                             "REVIEW(r!)"
                             "NEXT(n!)"
                             "BLOCKED(b@)"
                             "|"
                             "DONE(d@)"
                             "CANC(c@)"))))

(use-package ob-http
  :ensure t)

;; NOTE org babel
  (setq org-confirm-babel-evaluate nil)

  (org-babel-do-load-languages
   'org-babel-load-languages
   '((shell . t)
     (nix . t)
     (sql . t)
     ;; (bash . t)
     (lisp . t)
     (eshell . t)
     ;; (js-ts . t)
     (lisp . t)
     ;; (python-ts . t)
     (python . t)
     (http . t)
     (lua . t)))

(use-package ob-async
  :ensure t
  :init
  ;; NOTE see https://github.com/astahlman/ob-async/issues/75
  (defun no-hide-overlays (orig-fun &rest args)
    (setq org-babel-hide-result-overlays nil))

  (advice-add 'ob-async-org-babel-execute-src-block :before #'no-hide-overlays)

  (setq ob-async-no-async-languages-alist '("sh" "shell" "bash"))
  ;; (setq ob-async-no-async-languages-alist '("shell" "bash"))

  ;; (setq ob-async-no-async-languages-alist '())

  (setq ob-async-inject-variables
  "\\(\\borg-babel.+\\|tramp-kubernetes-namespace\\|tramp-kubernetes-context\\)")


  (add-hook 'ob-async-pre-execute-src-block-hook
      '(lambda ()
         (require 'ob-http)
         ))

  (add-hook 'ob-async-pre-execute-src-block-hook
      '(lambda ()
         (message "running async!")
         ))
  )

  (defun my/mode-line-activity-name ()
    "Return the current activity name formatted as [name]."
    (if-let* ((activity (and (bound-and-true-p activities-mode)
                             (activities-current))))
        (concat "[" (activities-activity-name activity) "] ")
      ""))

  (defun my/mode-line-modified ()
    "Return [+] if buffer is modified, empty string otherwise."
    (if (and (buffer-modified-p) (buffer-file-name))
        " [+]"
      ""))

(defun my/mode-line-vc ()
  "Return the git branch name."
  (if vc-mode
      (concat " " (substring-no-properties vc-mode 5))
    ""))

(setq-default mode-line-format
              '((:eval (my/mode-line-activity-name))
                (:propertize "%b" face bold)
                (my/emoji-mode (:eval (my/mode-line-emoji)))
                (:eval (my/mode-line-modified))
                mode-line-format-right-align
                "%l,%c"
                (:eval (my/mode-line-vc))
                " " mode-name
                " "))

(defun my/restore-default-mode-line-faces (&rest _)
  "Give active and inactive mode lines the classic raised Emacs edge."
  (interactive)
  (face-spec-set
   'mode-line-active
   '((((class color) (min-colors 88))
      :box (:line-width -1 :style released-button)
      :background "grey75" :foreground "black")
     (t :inverse-video t)))
  (face-spec-set
   'mode-line-inactive
   '((default :inherit mode-line)
     (((class color) (min-colors 88) (background light))
      :weight light
      :box (:line-width -1 :style released-button)
      :foreground "grey20" :background "grey90")
     (((class color) (min-colors 88) (background dark))
      :weight light
      :box (:line-width -1 :style released-button)
      :foreground "grey80" :background "grey30")))
  (force-mode-line-update t))

(advice-add 'load-theme :after #'my/restore-default-mode-line-faces)
(my/restore-default-mode-line-faces)

(use-package org-modern
  :ensure t
  :config
  (setq
   org-auto-align-tags nil
   org-tags-column 0
   org-catch-invisible-edits 'show-and-error
   org-special-ctrl-a/e t
   org-insert-heading-respect-content t
   org-hide-emphasis-markers t
   org-pretty-entities t
   org-agenda-tags-column 0
   org-modern-timestamp nil
   org-agenda-time-grid
   '((daily today require-timed)
     (800 1000 1200 1400 1600 1800 2000)
     " ┄┄┄┄┄ " "┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄")
   org-agenda-current-time-string
   "◀── now ─────────────────────────────────────────────────")

  (setq org-ellipsis " …")
  (set-face-attribute 'org-ellipsis nil :inherit 'default :box nil))
  ;; (with-eval-after-load 'org (global-org-modern-mode)))

(use-package org-agenda
  :ensure nil
  :config
  (defun my/org-agenda-get-org-files ()
    (delete-dups
     (org-ql-select
       (directory-files-recursively "~/.emacs.d.local/org" "\\.org$")
       '(or (todo) (clocked))
       :action (lambda ()
     (buffer-file-name)))))
  (add-hook
   'org-agenda-mode-hook
   (lambda () (setq org-agenda-files (my/org-agenda-get-org-files))))
  )

(use-package org-roam
  :ensure t
  :demand t
  :hook (org-mode . (lambda ()
          (org-roam--register-completion-functions-h)))
  :custom
  (org-roam-list-files-commands '(rg))
  ;; (org-roam-directory "~.emacs.d.local/org") ;; TODO https://github.com/org-roam/org-roam/pull/2479
  (org-roam-completion-everywhere t)
  :config
  (defvar my/org-roam-entities-capture-list '())

  (setq org-roam-db-location "~/.emacs.d.local/org-roam.db")

  (setq my/org-roam-entities-capture-list
  '(("p" "Personal")
    ))

  (setq org-roam-file-exclude-regexp "jira")

  ;; NOTE Buffer view
  (defun azr/org-roam-get-child-nodes (node)
    "Get list of child nodes of NODE, if NODE is a file."
    (unless (= 1 (org-roam-node-point node))
      (error "NODE is not a file."))
    (let ((file (org-roam-node-file node)))
      (->> (org-roam-node-list)
     (-filter (lambda (elt) (equal file (org-roam-node-file elt))))
     (-filter (lambda (elt) (/= 1 (org-roam-node-point elt)))))))

  (defun azr/org-roam-child-backlinks-section (node)
    "Like org-roam-backlinks-section but for backlinks to children nodes, if NODE is a file."
  (magit-insert-heading "hi!")
    (when-let ((backlinks (seq-sort #'org-roam-backlinks-sort (-flatten-n 1 (mapcar #'org-roam-backlinks-get (azr/org-roam-get-child-nodes node))))))
      (magit-insert-section (org-roam-backlinks)
  (magit-insert-heading "Backlinks (children):")
  (dolist (backlink backlinks)
    (org-roam-node-insert-section
     :source-node (org-roam-backlink-source-node backlink)
     :point (org-roam-backlink-point backlink)
     :properties (org-roam-backlink-properties backlink)))
  (insert ?\n))))

  (setq org-roam-mode-section-functions
  '(org-roam-backlinks-section
    azr/org-roam-child-backlinks-section
    org-roam-reflinks-section))


  (org-roam-setup)
  :general
  (my/leader-key "oc" 'org-roam-capture))

(use-package org-super-agenda
  :ensure t
  :after (evil-org)
  :config
  (setq org-super-agenda-header-map nil)
  ;; NOTE evil
  (org-super-agenda-mode)

  (setq
   org-agenda-custom-commands
   '(("p"
      "Personal"
      ((agenda "")
       (todo "" ((org-super-agenda-groups
      '((:name "Inbox"
         :and (:tag ("inbox") :not (:tag ("work")))))))))))))

;; NOTE my ssh quick switch
(with-eval-after-load 'activities
  (with-eval-after-load 'consult
    (defun consult--ssh-host-action (host)
      "Action to perform when selecting an SSH host."
      (my/activities-switch-or-create host)
      (let ((remote-dir (format "/ssh:%s:" host)))
        (dired remote-dir)))

    (defvar consult--source-ssh-hosts
      `(:name     "ssh"
                  :narrow   ?s
                  :category buffer
                  :face     consult-buffer
                  :history  buffer-name-history
                  :default  nil
                  :items    ,(lambda () (delete-dups (pcmpl-ssh-hosts)))
                  :action   ,#'consult--ssh-host-action)
      "SSH hosts source for `consult-buffer'.")

    (setq consult-buffer-sources (remove consult--source-ssh-hosts consult-buffer-sources))

    (add-to-list 'consult-buffer-sources 'consult--source-ssh-hosts 'append)
    ))

(use-package pcmpl-args
  :ensure t)

(use-package treesit
  :ensure nil
  :init
  (setq treesit-font-lock-level 4)
  ;; :config
  ;; (require 'tree-sitter-langs)
  :general
  (my/leader-bracket "f" 'treesit-beginning-of-defun)
  (my/leader-bracket-right "f" 'treesit-end-of-defun))

;; (use-package treesit-langs
;;   :demand t
;;   :config
;;   (treesit-langs-major-mode-setup))

(use-package python
  :ensure nil
  :init
  (setf python-indent-offset 2))

(use-package yasnippet
  :ensure t
  :delight (yas-minor-mode)
  :config
  (yas-global-mode)
  (yas-define-snippets 'org-mode
           '(("+prom" "* 👱 User" "Insert gptel prompt"))))

(use-package yasnippet-capf
  :ensure t
  :demand t
  :after cape
  :config
  (add-to-list 'completion-at-point-functions #'yasnippet-capf))

(use-package gptel
  :ensure t
  :config
  (require 'gptel-context)

  ;; NOTE org branching
  (setq gptel-org-branching-context t)

  (setq gptel-prompt-prefix-alist
  '((markdown-mode . "### ")
    (org-mode . "@👱User\n")
    (text-mode . "### ")))

  (setq gptel-response-prefix-alist
  '((org-mode . "@🤖Clanker\n")))

  (require 'gptel-integrations)
  (setq gptel-confirm-tool-calls nil)

  (setq gptel-default-mode 'org-mode)

  (add-hook 'gptel-context-buffer-mode-hook
      (lambda ()
        (evil-make-overriding-map gptel-context-buffer-mode-map 'normal)))

  (remove-hook 'gptel-mode-hook
         (lambda ()
     (unless (file-directory-p "~/.emacs.d.local/org/gpt")
       (make-directory "~/.emacs.d.local/org/gpt" t))
     (setq-local default-directory "~/.emacs.d.local/org/gpt")))

  (defun my/gptel-clear-contexts ()
    (interactive)
    (setq gptel-context--alist nil))

  (defun my/gptel/on-buf-appear (wind)
    (when-let* ((buf (current-buffer))
    (ctx-entry
     (org-find-exact-headline-in-buffer "Context"
                buf
                t)))
      (my/gptel-clear-contexts)
      (save-excursion
  (goto-char ctx-entry)
  (gptel-context--add-region
   buf
   ctx-entry
   (org-entry-end-position)))))

  ;; NOTE prepare gptel buffers
  (defun my/gptel/prepare-buf ()
    (save-excursion
      (goto-char (point-max))
      (insert (concat
         "* Context\n"
         "* Conversation\n"
         (alist-get 'org-mode gptel-prompt-prefix-alist))))

    (add-hook
     'window-selection-change-functions #'my/gptel/on-buf-appear nil t))

  (add-hook 'gptel-mode-hook #'my/gptel/prepare-buf)
  :general
  (my/leader-key
    "a i" #'gptel
    "a s" #'gptel-send
    "a c" #'my/gptel-clear-contexts)
  (:states 'normal :keymaps 'gptel-mode-map
     "?" #'gptel-menu))

(use-package sudo-edit
  :ensure t)

(use-package subed
  :ensure t
  :config
  ;; Remember cursor position between sessions
  (add-hook 'subed-mode-hook 'save-place-local-mode)
  ;; Break lines automatically while typing
  (add-hook 'subed-mode-hook 'turn-on-auto-fill)
  ;; Break lines at 40 characters
  (add-hook 'subed-mode-hook (lambda () (setq-local fill-column 40)))
  ;; Some reasonable defaults
  (add-hook 'subed-mode-hook 'subed-enable-pause-while-typing)
  ;; As the player moves, update the point to show the current subtitle
  (add-hook 'subed-mode-hook 'subed-enable-sync-point-to-player)
  ;; As your point moves in Emacs, update the player to start at the current subtitle
  (add-hook 'subed-mode-hook 'subed-enable-sync-player-to-point)
  ;; Replay subtitles as you adjust their start or stop time with M-[, M-], M-{, or M-}
  (add-hook 'subed-mode-hook 'subed-enable-replay-adjusted-subtitle)
  ;; Loop over subtitles
  (add-hook 'subed-mode-hook 'subed-enable-loop-over-current-subtitle)
  ;; Show characters per second
  (add-hook 'subed-mode-hook 'subed-enable-show-cps))

(use-package uniline
  :ensure t
  :bind ("C-<insert>" . uniline-mode))

(use-package mixed-pitch
  :ensure t
  :hook
  (org-mode . mixed-pitch-mode)
  (markdown-mode . mixed-pitch-mode))

(use-package golden-ratio
  :ensure t
  :delight (golden-ratio-mode)
  :config
  (setq golden-ratio-inhibit-functions '(my/test-fn))
  (setq golden-ratio-inhibit-functions '())

  (defun my/golden-ratio ()
    (interactive)
    (when (not (member major-mode golden-ratio-exclude-modes))
      (golden-ratio)))

  (define-advice select-window (:after (window &optional no-record) golden-ratio-resize-window)
    (my/golden-ratio)
    nil)

  (golden-ratio-mode -1))

(use-package lsp-pyright
  :ensure t
  :custom (lsp-pyright-langserver-command "pyright")
  :hook (python-ts-mode . (lambda ()
          (require 'lsp-pyright)
          (lsp))))

(use-package esh-autosuggest
    :ensure t
  :hook (eshell-mode . esh-autosuggest-mode))

(use-package dired-git-info
  :ensure t
  :config
  (setq dgi-auto-hide-details-p nil)
  (general-nmap
    :keymaps 'dired-mode-map
    ")" 'dired-git-info-mode))

(use-package sly
  :ensure t
  :config
  (add-to-list 'display-buffer-alist
         '("\\*sly-mrepl for sbcl\\*"
     (display-buffer-in-side-window)
     (side . bottom)
     (slot . 0) ;; -1 == L  0 == Mid 1 == R
     (window-height . 0.33) ;; take 2/3 on bottom left
     (window-parameters
      (no-delete-other-windows . nil)))))

(use-package magit-prime
  :ensure t
  :config
  (add-hook 'magit-pre-refresh-hook 'magit-prime-refresh-cache))

(use-package gptel-prompts
  :ensure t
  :demand t
  :after (gptel)
  :config
  (setq gptel-prompts-directory "~/.emacs.d.local/gpt/prompts")

  ;; NOTE per-project prompts
  (setq gptel-prompts-project-files
  '("CONVENTIONS.md"
    "CLAUDE.md"
    ".github/copilot-instructions.md"
    ".instructions.md"
    "README.md"
    "README.org"))

  (defvar my/gptel-common-directives
    '(nix-shell
      org
      org-babel
      coding)
    "List of directive symbols to prepend to project-specific prompts.")

  (defun my/gptel-project-with-common ()
    "Project conventions with common prompts prepended."
    (let* ((project-prompt (gptel-prompts-project-conventions))
     (common-prompts (mapconcat
          (lambda (name)
            (when-let ((directive (alist-get name gptel-directives)))
        (when (stringp directive)
          directive)))
          my/gptel-common-directives
          "\n\n")))
      (concat
       common-prompts
       "\n\n"
       (or project-prompt ""))))

  (setf (alist-get 'default gptel-directives) #'my/gptel-project-with-common)

  ;; NOTE presets !

  ;; (setq my/gptel-common-tools
  ;;   '("search_repositories"
  ;;     "search_code"
  ;;     "get_file_contents"))

  (gptel-make-preset 'empty
    :description "Preset to clear tools."
    :include-context t
    :tools '())

  (gptel-make-preset 'testing
    :system #'my/gptel/org-get-link-contents-recursive
    :track-media nil
    :use-tools nil
    )

  (gptel-make-preset 'eshell
    :description "Preset to generate an Eshell command."
    :system (lambda () "Generate only valid eshell commands for this request.

IMPORTANT: Return ONLY the eshell command(s), no explanations, no markdown, no backticks. Just the raw command that can be executed directly in eshell.")
    :use-context nil
    :model 'gemini-2.5-flash-preview-05-20
    :pre (lambda ()
     (setq-local gptel--set-buffer-locally t)
     (my/gptel-clear-contexts))
    :include-reasoning nil
    :use-tools nil
    :in-place t
    :tools '())

  (gptel-make-preset 'emacs
    :description "Preset for Emacs Lisp evaluation."
    :include-tool-results t
    :confirm-tool-calls t
    :tools '("emacs_eval"))

  (gptel-make-preset 'git
    :description "Preset for Github."
    :tools '("search_repositories" "search_code" "get_file_contents"))

  ;; NOTE auto presets
  (defvar-local gptel-auto-preset nil
    "Preset name (symbol) to automatically apply in this buffer.")

  (defun gptel--auto-apply-preset ()
    "Automatically apply preset specified by `gptel-auto-preset'."
    (message "auto preset: %S" gptel-auto-preset)
    (when gptel-auto-preset
      (let ((preset (alist-get gptel-auto-preset gptel--known-presets)))
  (if preset
      (progn
        (gptel--apply-preset preset
           (lambda (sym val)
             (gptel--set-with-scope sym val t)))
        (message "Applied gptel preset %s"
           (propertize (symbol-name gptel-auto-preset)
        'face 'transient-value)))
    (warn "gptel preset '%s' not found" gptel-auto-preset)))))

  (add-hook 'gptel-mode-hook #'gptel--auto-apply-preset)

  (setq gptel-track-media t)

  (gptel-prompts-update)
  (gptel-prompts-add-update-watchers))

(use-package auth-source-pass
  :config
  (auth-source-pass-enable))

(use-package auth-source
  :after auth-source-pass
  :init
  (setq auth-sources '(password-store)))

(use-package org-ql
  :ensure t)

(use-package async
  :ensure t
  :config
  (dired-async-mode 1)
  (async-bytecomp-package-mode 1))

(use-package org-block-capf
  :ensure t
  :config
  (add-hook 'org-mode-hook #'org-block-capf-add-to-completion-at-point-functions))

(use-package org-rich-yank
  :ensure t
  :demand t
  :general
  (:states 'normal :keymaps 'org-mode-map
     "p" 'org-rich-yank))

(use-package org-super-links
  :ensure t
  :config
  (setq
   org-transclusion-exclude-elements '(property-drawer
               keyword)
   org-transclusion-extensions-loaded t
   org-transclusion-extensions '(org-transclusion-src-lines
         org-transclusion-font-lock
         org-transclusion-indent-mode))
  ;; (org-transclusion-load-extensions-maybe t)

  (defun my/org-transclusion-add ()
    "`org-transclusion' +1 relative to current level."
   (interactive)
    (org-transclusion-check-add)
    (let ((level (1+ (or (org-current-level) 0))))
      (end-of-line)
      (insert (format " :level %d" level))
      (org-transclusion-add)))

  (advice-remove 'org-transclusion-add #'my/org-transclusion-add)

  (define-fringe-bitmap 'org-transclusion-fringe-bitmap
    [17 34 68 136 68 34 17]
    nil nil 'center))

(use-package epa
  :config
  (setq epa-file-encrypt-to '(""))
  (setq epa-file-select-keys nil))

;; pass view
(add-hook
 'pass-view-mode-hook
 (lambda ()
   (setq-local epa-file-encrypt-to '(""))))

;; (use-package visible-auto-revert
;;   :config
;;   (visible-auto-revert-mode +1))

(use-package proced
  :init
  (defun my/proced-kill-processes ()
    "Kill all marked processes, or the process at point if there are no marks."
    (interactive)
    (if-let* ((processes (proced-marked-processes))
        (process-pids (mapconcat
           #'number-to-string
           (mapcar #'car processes) ", "))
        ((y-or-n-p (format "🗡️ Kill processes with PIDs: %s? " process-pids))))
  (progn
    (proced-send-signal "KILL" processes)
    (message "📟 Sent KILL signal to processes with PIDs: %s" process-pids))
      (message "🤔 No processes marked or at point.")))
  :general (general-nmap :keymaps 'proced-mode-map
       "d" 'my/proced-kill-processes))

(use-package smerge-mode
  :after hydra
  :config
  (defhydra unpackaged/smerge-hydra
    (:color pink :hint nil :post (smerge-auto-leave))
    "
^Move^       ^Keep^               ^Diff^                 ^Other^
^^-----------^^-------------------^^---------------------^^-------
_n_ext       _b_ase               _<_: upper/base        _C_ombine
_p_rev       _u_pper              _=_: upper/lower       _r_esolve
^^           _l_ower              _>_: base/lower        _k_ill current
^^           _a_ll                _R_efine
^^           _RET_: current       _E_diff
"
    ("n" smerge-next)
    ("p" smerge-prev)
    ("b" smerge-keep-base)
    ("u" smerge-keep-upper)
    ("l" smerge-keep-lower)
    ("a" smerge-keep-all)
    ("RET" smerge-keep-current)
    ("\C-m" smerge-keep-current)
    ("<" smerge-diff-base-upper)
    ("=" smerge-diff-upper-lower)
    (">" smerge-diff-base-lower)
    ("R" smerge-refine)
    ("E" smerge-ediff)
    ("C" smerge-combine-with-next)
    ("r" smerge-resolve)
    ("k" smerge-kill-current)
    ("ZZ" (lambda ()
      (interactive)
      (save-buffer)
      (bury-buffer))
     "Save and bury buffer" :color blue)
    ("q" nil "cancel" :color blue))
  :hook (magit-diff-visit-file . (lambda ()
     (when smerge-mode
       (unpackaged/smerge-hydra/body)))))

(use-package sops
  :ensure t
  :bind (("C-c C-c" . sops-save-file)
   ("C-c C-k" . sops-cancel)
   ("C-c C-d" . sops-edit-file))
  :init
  (global-sops-mode -1))

(use-package ejc-sql
  :ensure t
  :config

  ;; NOTE this makes it possible for ejc-sql to pull deps outside of the nix store
  (setq ejc-sql-lib-path
  (clojure-project-dir
   (file-name-directory (find-library-name "ejc-sql"))))
  (setq ejc-repl-dir "/tmp/ejc-sql")
  (unless (file-directory-p ejc-repl-dir)
    (copy-directory ejc-sql-lib-path ejc-repl-dir nil t t)
    (set-file-modes ejc-repl-dir 493))
  (defun find-library-name-overriding-ejc (lib-name)
    "Replace the library dir of ejc-sql"
    (when (string= lib-name "ejc-sql") (format "%s/ejc-sql.el" ejc-repl-dir)))
  (advice-add 'find-library-name :before-until #'find-library-name-overriding-ejc)

  (add-hook 'ejc-sql-connected-hook
      (lambda ()
        (ejc-set-fetch-size 100)
        (ejc-set-max-rows 100)
        (ejc-set-show-too-many-rows-message t)
        (ejc-set-column-width-limit nil)
        (ejc-set-use-unicode t))))

(use-package ox-gfm
  :ensure t
  :config
  (require 'ox-gfm nil t))

(use-package buffer-terminator
  :ensure t
  :custom
  (buffer-terminator-verbose nil)
  (buffer-terminator-inactivity-timeout (* 30 60)) ; 30 minutes
  (buffer-terminator-interval (* 10 60)) ; 10 minutes
  :config
  (buffer-terminator-mode 1)
  (setq buffer-terminator-rules-alist
  '((keep-buffer-property . special))))

(defun my/delete-text-props ()
  (interactive)
  (let ((inhibit-read-only t)) (set-text-properties (point-min) (point-max) ())))

(use-package mwr
  :ensure t
  :delight
  (mwr-mode)
  (mwr-golden-ratio-mode)
  :config
  (setq mwr-resize-step 40)
  (mwr-mode t)
  (mwr-golden-ratio-mode nil))

(use-package embark-grep
  :ensure t
  :hook (grep-mode . embark-grep-mode))

(use-package ef-themes
  :ensure t
  :demand t
  :config
  (setq modus-themes-mixed-fonts nil)
  ;; (ef-themes-load-theme 'ef-cherie)
  ;; (load-theme 'dark-laptop t)
  ;; (load-theme 'autumn-light t)

  (variable-pitch-mode nil)
  (buffer-face-mode 0)
  ;; (custom-set-faces
  ;;  '(mode-line ((t :box (:line-width -1 :style released-button)))))
  ;; (set-face-attribute 'mode-line nil :box (face-foreground 'ef-themes-heading-0 nil t))
  ;; (set-face-attribute 'mode-line-inactive nil :box (face-foreground 'shadow nil t))

  ;; (set-face-attribute 'mode-line nil :box (face-foreground "black" nil t))
  ;; (set-face-attribute 'mode-line-inactive nil :box (color "red"))
  ;; (set-face-attribute 'mode-line-active nil
  ;;                     :height 120
  ;;                     :box `(:line-width -1 :color ,(my/darken-color (my/get-color-from-palette 'bg-mode-line) 10) :style released-button))

  ;; (set-face-attribute 'mode-line-inactive nil
  ;;                     :height 120
  ;;                     :box `(:line-width -1 :color ,(my/darken-color (my/get-color-from-palette 'bg-mode-line) 60) :style released-button))
  )


(use-package eca
  :ensure t
  :commands eca)

(use-package claude-code-ide
  :ensure t
  :config
  (claude-code-ide-emacs-tools-setup)
  (setq claude-code-ide-window-width 50)
  (setq claude-code-ide-cli-extra-flags "--dangerously-skip-permissions")
  (setq claude-code-ide-terminal-backend 'ghostel))

(use-package agent-shell
  :ensure t
  :config
  (setq agent-shell-header-style 'text
        agent-shell-preferred-agent-config 'codex
        agent-shell-session-strategy 'new
        agent-shell-openai-default-model-id "gpt-6.2-astra"
        agent-shell-openai-default-config-options '(("reasoning_effort" . "xhigh"))
        agent-shell-openai-default-session-mode-id "agent-full-access"
        agent-shell-show-context-usage-indicator t
        agent-shell-busy-indicator-frames nil
        agent-shell-prompt-busy-frames '("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")
        agent-shell-chat-mode-enabled nil)

  (my/leader-key
    "a a" #'agent-shell-openai-start-codex
    "a m" #'agent-shell-set-session-model
    "a t" #'agent-shell-set-session-thought-level)

  (defun my/agent-shell-hide-full-access (header)
    "Hide the Full access mode label in the agent-shell HEADER."
    (when (equal (alist-get :mode-name header) "Full access")
      (setf (alist-get :mode-name header) nil))
    header)

  (advice-add 'agent-shell--make-header-model :filter-return
              #'my/agent-shell-hide-full-access)

  (defconst my/agent-shell-context-colors
    ["#52c788" "#70cc7d" "#8ed072" "#abd469" "#c8d661" "#e4d65c"
     "#f2c75b" "#f6ae59" "#f69559" "#f17c5c" "#e96163"]
    "Colors of the context bar's segments from empty to full.")

  (defun my/agent-shell-context-bar (usage used size)
    "Show the context bar and USED/SIZE token counts, with USAGE on hover."
    (let* ((fraction (max 0.0 (min 1.0 (/ (float used) size))))
           (filled (round (* fraction (length my/agent-shell-context-colors))))
           (bar (cl-loop for color across my/agent-shell-context-colors
                         for i from 0
                         concat (propertize "━" 'face (if (< i filled)
                                                          (list :foreground color)
                                                        'shadow)))))
      (when (and (display-graphic-p) (image-type-available-p 'svg))
        (let ((image (format "<svg xmlns='http://www.w3.org/2000/svg' width='80' height='6'>
<defs><linearGradient id='g' gradientUnits='userSpaceOnUse' x2='80' y2='0'>
<stop stop-color='#52c788'/><stop offset='.5' stop-color='#e4d65c'/>
<stop offset='1' stop-color='#e96163'/></linearGradient></defs>
<rect width='80' height='6' fill='%s'/>
<rect width='%d' height='6' fill='url(#g)'/></svg>"
                             (if (eq (frame-parameter nil 'background-mode) 'dark)
                                 "#454545" "#cecece")
                             (round (* 80 fraction)))))
          (put-text-property 0 (length bar) 'display
                             (create-image image 'svg t :ascent 'center) bar)))
      (propertize
       (concat bar (format " %s/%s tokens"
                           (agent-shell--format-number-compact used)
                           (agent-shell--format-number-compact size)))
       'help-echo (format "%d of %d context tokens\n%s"
                          used size (agent-shell--format-usage usage)))))

  (advice-add 'agent-shell--context-usage-indicator-bar :override
              #'my/agent-shell-context-bar)

  (setq agent-shell-busy-submit-default-function #'agent-shell-busy-submit-steer)
  (setq agent-shell-busy-submit-override-function #'agent-shell-busy-submit-queue)

  (defface my/agent-shell-input-row
    '((((background dark))  :inherit default :background "#202020" :extend t)
      (((background light)) :inherit default :background "#eeeeee" :extend t))
    "Subtle background for a user message in agent-shell.")

  (defface my/agent-shell-fold-indicator
    '((t :family "DejaVu Sans Mono" :height 0.8))
    "Small, single-column triangles for collapsible Agent Shell sections.")

  (defun my/agent-shell-style-lines (beg end)
    "Style user rows, reply markers, and fold indicators in BEG to END."
    (save-excursion
      (goto-char beg)
      (setq beg (pos-bol))
      (goto-char (max beg (1- end)))
      (forward-line 1)
      (setq end (point))
      (remove-overlays beg end 'my/agent-shell-turn t)
      (goto-char beg)
      (let ((draft (agent-shell--prompt-input-start)))
        (while (< (point) end)
          (let* ((start (point))
                 (faces (ensure-list (get-text-property start 'font-lock-face)))
                 (id (alist-get :qualified-id (get-text-property start 'agent-shell-ui-state)))
                 overlay)
            (forward-line 1)
            (cond
             ((eq (get-text-property start 'agent-shell-ui-section) 'indicator)
              ;; Agent Shell copies the indicator's properties when it flips direction.
              (with-silent-modifications
                (add-text-properties
                 start (next-single-property-change start 'agent-shell-ui-section nil (point))
                 '(face my/agent-shell-fold-indicator font-lock-face my/agent-shell-fold-indicator))))
             ((or (and draft (>= start draft))
                  (seq-intersection faces '(comint-highlight-prompt agent-shell-prompt
                                            comint-highlight-input agent-shell-input)))
              (setq overlay (make-overlay start (point) nil t))
              (overlay-put overlay 'face 'my/agent-shell-input-row))
             ((and id (string-suffix-p "-agent_message_chunk" id)
                   (or (= start (point-min))
                       (not (equal id (alist-get :qualified-id
                                                 (get-text-property (1- start) 'agent-shell-ui-state))))))
              (setq overlay (make-overlay start (1+ start) nil t))
              (overlay-put overlay 'line-prefix "• ")))
            (when overlay
              (overlay-put overlay 'my/agent-shell-turn t)
              (overlay-put overlay 'evaporate t)))))))

  (defun my/agent-shell-style-rendered-line (&rest _)
    "Style the first row after agent-shell renders a narrowed Markdown fragment."
    ;; The renderer marks its output fontified, bypassing jit-lock.
    (let ((start (point-min)))
      (save-restriction
        (widen)
        (my/agent-shell-style-lines start (1+ start)))))

  (defun my/agent-shell-style-input ()
    "Draw conversation markers and user backgrounds as the shell is displayed."
    (face-remap-set-base 'comint-highlight-prompt 'default)
    (face-remap-set-base 'comint-highlight-input 'default)
    (add-hook 'jit-lock-functions #'my/agent-shell-style-lines nil t)
    (add-function :after (local 'agent-shell-markdown-render-function)
                  #'my/agent-shell-style-rendered-line)
    (my/agent-shell-style-lines (point-min) (point-max)))
  (add-hook 'agent-shell-mode-hook #'my/agent-shell-style-input)

  (defun my/agent-shell-compact-prompt (config)
    "Show only the chevron in CONFIG's prompt, keeping the full text for comint."
    (let ((prompt (alist-get :shell-prompt config)))
      (when (and prompt (string-suffix-p "> " prompt))
        (setf (alist-get :shell-prompt config)
              (concat (propertize (substring prompt 0 -2) 'display "") "> "))))
    config)
  (advice-add 'agent-shell-make-agent-config :filter-return #'my/agent-shell-compact-prompt)

  (defun my/agent-shell-edit-prompt-context ()
    "Return (DRAFT PREVIOUS-REPLY-ID) for the submitted prompt at point."
    (save-excursion
      (let ((origin (point))
            (regexp (shell-maker-prompt-regexp shell-maker--config))
            previous selected input-start next)
        ;; Match real comint prompts, including ones replayed by session/load.
        (goto-char (point-min))
        (while (and (not next) (shell-maker--re-search-forward-prompt regexp))
          (if (> (match-beginning 0) origin)
              (setq next (match-beginning 0))
            (setq previous selected
                  selected (match-beginning 0)
                  input-start (match-end 0))))
        (unless selected (user-error "Move to a submitted prompt first"))
        (let* ((end (progn (goto-char input-start)
                           (car (shell-maker--find-marker
                                 "<shell-maker-end-of-prompt>" (or next (point-max))))))
               reply-id restored)
          (unless (and end (<= origin end))
            (user-error "Move to the prompt you want to edit"))
          (goto-char (or previous (point-min)))
          (while (< (point) selected)
            (let ((id (map-elt (get-text-property (point) 'agent-shell-ui-state)
                               :qualified-id)))
              (cond
               ((equal id "bootstrapping-restore_truncated_history")
                (user-error "Earlier turns are hidden here; reload with full history"))
               ((member id '("bootstrapping-resumed_session" "bootstrapping-forked_session"))
                (setq restored t))
               ((and id (string-match
                         (rx string-start (+ digit) "-" (group (+ any))
                             "-agent_message_chunk" string-end)
                         id))
                (setq reply-id (match-string 1 id)))))
            (goto-char (next-single-property-change
                        (point) 'agent-shell-ui-state nil selected)))
          (when (and previous (not reply-id))
            (user-error "The previous interaction has no identifiable Codex reply"))
          (when (and (not previous) restored
                     (not (string-suffix-p
                           "-user_message_chunk"
                           (or (map-elt (get-text-property selected 'agent-shell-ui-state)
                                        :qualified-id) ""))))
            (user-error "Earlier prompts may be hidden; reload with full history"))
          (list (string-remove-suffix "\n" (buffer-substring-no-properties input-start end))
                reply-id)))))

  (defun my/agent-shell-edit-prompt-at-point ()
    "Open a Codex branch with the selected prompt ready to edit."
    (interactive)
    (let* ((config (map-elt agent-shell--state :agent-config))
           (session (agent-shell-session-id))
           (decorate (map-elt agent-shell--state :outgoing-request-decorator)))
      (unless (and session (eq (map-elt config :identifier) 'codex))
        (user-error "This command needs an active Codex shell"))
      (pcase-let* ((`(,draft ,reply-id) (my/agent-shell-edit-prompt-context)))
        (when (and reply-id (not (map-elt agent-shell--state :supports-session-fork)))
          (user-error "This agent does not advertise session forking"))
        (let ((branch
               (agent-shell--start
                :config config :cwd (agent-shell-cwd) :session-strategy 'new
                :new-session t :no-focus t :fork-session-id (and reply-id session)
                :outgoing-request-decorator
                (lambda (request)
                  (when decorate (setq request (funcall decorate request)))
                  (when (and reply-id (equal (alist-get :method request) "session/fork"))
                    (setq request (copy-tree request))
                    (let ((params (alist-get :params request)))
                      (setf (alist-get 'fork
                                       (alist-get 'air
                                                  (alist-get 'jetbrains (alist-get '_meta params))))
                            `((version . 1) (messageId . ,reply-id)))
                      (setf (alist-get :params request) params))
                    (setq reply-id nil))
                  request))))
          (with-current-buffer branch
            (setq-local agent-shell-session-fork-restore-history t)
            (setq-local agent-shell-session-restore-verbosity 'full))
          (agent-shell--display-buffer branch)
          (with-current-buffer branch
            (goto-char (point-max))
            (insert draft)
            (evil-insert-state))))))

  (with-eval-after-load 'evil
    (evil-define-key 'normal agent-shell-mode-map
      (kbd "g z") #'my/agent-shell-edit-prompt-at-point)))

;; (use-package telephone-line
;;   :ensure t
;;   :config
;;   (setq telephone-line-primary-left-separator 'telephone-line-gradient
;;         telephone-line-secondary-left-separator 'telephone-line-nil
;;         telephone-line-primary-right-separator 'telephone-line-gradient
;;         telephone-line-secondary-right-separator 'telephone-line-nil)
;;   (setq telephone-line-height 24
;;         telephone-line-evil-use-short-tag t)
;;   (telephone-line-mode 1))

(defun my/window-at-bottom-p (window)
  "Return non-nil if WINDOW is showing the bottom of its buffer."
  (interactive `(,(selected-window)))
  (with-selected-window window
    (<= (- (point-max) (window-end window t)) 1)))

(use-package ghostel
  :ensure nil
  :commands (ghostel ghostel-project ghostel-other)
  :config
  (defun my/ghostel-mode-hook ()
    (setq-local cursor-in-non-selected-windows nil)

    ;; (face-remap-add-relative 'default :family "Dejavu Sans Mono")

    (hl-line-mode -1)
    (display-line-numbers-mode 0))
  (add-hook 'ghostel-mode-hook #'my/ghostel-mode-hook)

  (define-obsolete-function-alias #'eat #'ghostel "0.1.0")
  (define-obsolete-function-alias #'vterm #'ghostel "0.1.0"))

(use-package evil-ghostel
  :ensure nil
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode)
  :config
  (setq evil-ghostel-escape 'evil)
  (defun my/ghostel-toggle-escape ()
    "Toggle ghostel ESC routing between `evil' and `auto'."
    (interactive)
    (evil-ghostel-toggle-send-escape
     (if (eq evil-ghostel--escape-mode 'evil) 1 3)))
  (define-key ghostel-mode-map (kbd "C-c C-z") #'my/ghostel-toggle-escape))

(use-package flash
  :ensure t
  :commands (flash-jump flash-jump-continue
             flash-treesitter)
  :custom
  (flash-multi-window t)
  :init
  (with-eval-after-load 'evil
    (require 'flash-evil)
    (flash-evil-setup t))
  (general-nmap "S" 'flash-jump)
  (general-nmap "t" 'flash-treesitter)
  :config
  (require 'flash-isearch)
  (flash-isearch-mode 1))

(use-package catppuccin-theme
  :ensure t
  :demand t
  :config
  (setq catppuccin-flavor 'mocha)
  (setq catppuccin-italic-comments nil)
  (setq catppuccin-italic-variables nil)
  ;; Black background (matching nvim catppuccin config)
  (catppuccin-set-color 'base "#000000")
  (catppuccin-set-color 'mantle "#000000")
  (catppuccin-set-color 'crust "#000000")
  ;; (catppuccin-reload)
  ;; Soft grey mode-line (catppuccin mocha surface0/surface1)
  (set-face-attribute 'mode-line nil
                      :background "#313244" :foreground "#cdd6f4"
                      :box `(:line-width 1 :color "#45475a"))
  (set-face-attribute 'mode-line-inactive nil
                      :background "#1e1e2e" :foreground "#6c7086"
                      :box '(:line-width -1 :style released-button))
  ;; Make vertico/consult selection highlight more visible
  (set-face-attribute 'highlight nil
                      :background "#45475a"))

(use-package clipetty
  :ensure t
  :hook (after-init . global-clipetty-mode))

(add-to-list 'custom-theme-load-path (concat my/home "/.emacs.d.local/themes"))
(when-let* ((f (concat my/home "/.emacs.d.local/init.local.el"))
            ((file-exists-p f)))
  (load (concat my/home "/.emacs.d.local/init.local.el")))

;; TODO prob make it reeval init.el
(defun twist-reload-from-manifest (&optional manifest-file)
  "Reload package paths and autoloads from MANIFEST-FILE.
When called interactively, choose the manifest from a built Emacs package.
Already-loaded packages remain in memory with old code."
  (interactive
   (list (read-file-name "Twist manifest: "
                         (file-name-directory user-init-file)
                         nil t "twist-manifest.json")))
  (let ((manifest-file (or manifest-file twist-current-manifest-file)))
    (unless (file-exists-p manifest-file)
      (user-error "Manifest file not found: %s" manifest-file))
    (let* ((json-object-type 'alist)
           (json-array-type 'list)
           (json-key-type 'symbol)
           (manifest (json-read-file manifest-file))
           (elisp-packages (alist-get 'elispPackages manifest))
           (exec-packages (alist-get 'executablePackages manifest))
           (info-path (alist-get 'infoPath manifest))
           (native-load-path (alist-get 'nativeLoadPath manifest))
           (new-paths (mapcar #'cdr elisp-packages))
           (new-exec-paths (mapcar #'identity exec-packages)))
      ;; Filter out old twist package paths from load-path.
      ;; Twist packages live under /nix/store/.../share/emacs/site-lisp/
      ;; Built-in paths contain /share/emacs/<version>/lisp/ and are kept.
      (setq load-path
            (append new-paths
                    (seq-remove
                     (lambda (p)
                       (and (string-prefix-p "/nix/store/" p)
                            (string-match-p "/share/emacs/site-lisp/" p)))
                     load-path)))
      (delete-dups load-path)
      ;; Update exec-path similarly
      (when new-exec-paths
        (setq exec-path
              (append new-exec-paths
                      (seq-remove
                       (lambda (p)
                         (and (string-prefix-p "/nix/store/" p)
                              (not (string-match-p "/emacs-[0-9]" p))))
                       exec-path)))
        (delete-dups exec-path))
      ;; Update Info-directory-list for manuals
      (when info-path
        (require 'info)
        (setq Info-directory-list
              (cons info-path
                    (seq-remove
                     (lambda (p)
                       (and (string-prefix-p "/nix/store/" p)
                            (string-match-p "/share/info\\'" p)
                            ;; Keep Emacs's own info dir
                            (not (string-match-p "/emacs-[0-9]" p))))
                     Info-directory-list)))
        (delete-dups Info-directory-list))
      ;; Update native-comp-eln-load-path for native compilation cache
      (when (and native-load-path (boundp 'native-comp-eln-load-path))
        (setq native-comp-eln-load-path
              (cons native-load-path
                    (seq-remove
                     (lambda (p)
                       (and (string-prefix-p "/nix/store/" p)
                            (string-match-p "/share/emacs/native-lisp/" p)))
                     native-comp-eln-load-path)))
        (delete-dups native-comp-eln-load-path))
      ;; Reload autoloads from new paths
      (dolist (path new-paths)
        (dolist (f (directory-files path t "-autoloads\\.el\\'"))
          (load f t t)))
      (message "twist: reloaded %d package paths from manifest" (length new-paths)))))


;; (use-package gruvbox-theme
;;   :ensure t
;;   :config
;;   (setq load-prefer-newer t)
;;   (load-theme 'gruvbox-dark-medium t)
;;
;;   (set-face-attribute 'mode-line-active nil
;;                       :background "#504945" :foreground "#ebdbb2"
;;                       :box nil)
;;
;;   (custom-set-faces
;;    '(fringe ((t (:background "#000000" :foreground "#504945"))))))

(use-package consult-gh
  :ensure t
  :after consult
  :config
  (setq consult-gh-default-clone-directory "~/Documents"))

;; Load the theme before spacious-padding so its mode hook can resolve
;; modus palette entries (otherwise faces get nil bg → "unspecified-bg").
(modus-themes-select 'modus-vivendi)

;; spaced padding for gui
(use-package spacious-padding
  :ensure t
  :config
  (setq spacious-padding-widths
        '( :internal-border-width 0      ; No
           :header-line-width 0          ; No
           :mode-line-width 0            ; No
           :tab-width 0                  ; No
           :right-divider-width 0       ; Gaps   between windows (like i3gaps)
           :fringe-width 0               ; Keep   default fringe
           :left-fringe-width 12
           :scroll-bar-width 0))         ; No

  (defun my/fix-spacious-padding-colors ()
    (let ((bg (modus-themes--retrieve-palette-value 'bg-dim (modus-themes-get-theme-palette))))
      (custom-set-faces
       `(fringe ((t :background ,bg)))
       `(margin ((t :background ,bg)))
       `(line-number ((t :background ,bg))))))

  (add-hook 'spacious-padding-mode-hook #'my/fix-spacious-padding-colors)
  (advice-add 'load-theme :after (lambda (&rest _) (spacious-padding-mode spacious-padding-mode)))

  (setq spacious-padding-subtle-frame-lines
        nil)

  ;; Prevent spacious-padding from setting mode-line faces at theme level.
  ;; With :mode-line-width 0, spacious-padding creates empty face specs
  ;; that override our custom backgrounds. This advice blocks that.
  (require 'cl-lib)
  (defun my/spacious-padding-preserve-mode-line (orig-fun theme &rest args)
    "Filter out mode-line faces when spacious-padding sets its theme."
    (if (eq theme 'spacious-padding)
        (apply orig-fun theme
               (cl-remove-if (lambda (spec)
                               (memq (car spec) '(mode-line-active mode-line-inactive)))
                             args))
      (apply orig-fun theme args)))
  (advice-add 'custom-theme-set-faces :around #'my/spacious-padding-preserve-mode-line)

  (spacious-padding-mode 1))

;; font stuff
(set-face-attribute 'default nil :height 164)

(defun my/org-change-font ()
  (interactive)
  ;; (setq buffer-face-mode-face '(:family "Helvetica Neue" :height 155))

  (variable-pitch-mode)
  (buffer-face-mode)

  (let ((base 1.0)
        (coefficient 0.12))
    (dolist (i (number-sequence 1 8))
      (let ((face (intern (format "org-level-%d" i)))
            (offset (if (< i 4)
                        (- 4 i)
                      (- i 4))))
        (set-face-attribute face nil
                            :font "Arimo Nerd Font"
                            :weight 'bold
                            :height (+ base (* coefficient offset)))
        ))))

(set-face-attribute 'variable-pitch nil :font "Arimo Nerd Font")

(add-hook 'org-mode-hook #'my/org-change-font)

;; evil + minibuf fix
(with-eval-after-load 'evil
  (evil-set-initial-state 'minibuffer-mode 'insert)
  (evil-set-initial-state 'minibuffer-inactive-mode 'emacs))

;; Also use hook as backup
(add-hook 'minibuffer-setup-hook
          (lambda ()
            (when (bound-and-true-p evil-mode)
              (evil-insert-state))))

;; NOTE open curr dir
(defun my/open-curr-dir ()
  (interactive)
  (if (derived-mode-p 'magit-status-mode)
      (dired (or (magit-toplevel) default-directory))
    (let ((buf (current-buffer)))
      (dired-jump)
      ;; (kill-buffer buf)
      )))

;; Bind in both normal and motion states so `\' can't fall through to
;; motion state's default `evil-execute-in-emacs-state'.
(with-eval-after-load 'general
  (general-define-key :states '(normal motion) "\\" #'my/open-curr-dir))



(defun my/frame-tweaks (frame)
  (when (display-graphic-p frame)
    (set-fontset-font t 'emoji (font-spec :family "Noto Color Emoji") frame 'prepend)
    (dolist (range '((#x2200 . #x22FF)
                     (#x2300 . #x23FF)
                     (#x25A0 . #x25FF)
                     (#x2600 . #x26FF)
                     (#x2700 . #x27BF)))
      (set-fontset-font t range (font-spec :family "DejaVu Sans Mono") frame))))
(my/frame-tweaks (selected-frame))
(add-hook 'after-make-frame-functions #'my/frame-tweaks t)

;; modus shit
;; theme is loaded earlier (inside spacious-padding :config) so the
;; spacious-padding-mode-hook can resolve modus palette entries.

(use-package hl-todo
  :ensure t
  :hook (prog-mode . hl-todo-mode)
  :config
  (setq hl-todo-highlight-punctuation ":")

  (defun my/setup-hl-todo-faces (&rest _)
    "Define hl-todo faces based on the current theme palette."
    (defface my/annotation-yellow
      `((t (:foreground ,(my/get-color-from-palette 'yellow)
                        :background ,(my/ef-transparent-color (color-name-to-rgb (my/get-color-from-palette 'bg-yellow-subtle)) 0.8)
                        :weight bold)))
      "Face for TODO keyword.")
    (defface my/annotation-red
      `((t (:foreground ,(my/get-color-from-palette 'red)
                        :background ,(my/ef-transparent-color (color-name-to-rgb (my/get-color-from-palette 'bg-red-subtle)) 0.8)
                        :weight bold)))
      "Face for FIXME keyword.")
    (defface my/annotation-blue
      `((t (:foreground ,(my/get-color-from-palette 'blue)
                        :background ,(my/ef-transparent-color (color-name-to-rgb (my/get-color-from-palette 'bg-blue-subtle)) 0.8)
                        :weight bold)))
      "Face for HACK keyword.")
    (defface my/annotation-magenta
      `((t (:foreground ,(my/get-color-from-palette 'magenta)
                        :background ,(my/ef-transparent-color (color-name-to-rgb (my/get-color-from-palette 'bg-magenta-subtle)) 0.8)
                        :weight bold)))
      "Face for REVIEW keyword.")
    (defface my/annotation-green
      `((t (:foreground ,(my/get-color-from-palette 'green)
                        :background ,(my/ef-transparent-color (color-name-to-rgb (my/get-color-from-palette 'bg-green-subtle)) 0.8)
                        :weight bold)))
      "Face for NOTE keyword.")
    (defface my/annotation-cyan
      `((t (:foreground ,(my/get-color-from-palette 'cyan)
                        :background ,(my/ef-transparent-color (color-name-to-rgb (my/get-color-from-palette 'bg-cyan-subtle)) 0.8)
                        :weight bold)))
      "Face for DEPRECATED keyword.")
    ;; Define faces with transparent backgrounds
    (defface hl-todo-face-todo
      '((t (:inherit my/annotation-yellow)))
      "Face for TODO keyword.")
    (defface hl-todo-face-fixme
      '((t (:inherit my/annotation-red)))
      "Face for FIXME keyword.")
    (defface hl-todo-face-blocked
      '((t (:inherit my/annotation-red)))
      "Face for BLOCKED keyword.")
    (defface hl-todo-face-canc
      '((t (:inherit my/annotation-red)))
      "Face for CANC keyword.")
    (defface hl-todo-face-hack
      '((t (:inherit my/annotation-blue)))
      "Face for HACK keyword.")
    (defface hl-todo-face-next
      '((t (:inherit my/annotation-blue)))
      "Face for NEXT keyword.")
    (defface hl-todo-face-review
      '((t (:inherit my/annotation-yellow)))
      "Face for REVIEW keyword.")
    (defface hl-todo-face-note
      '((t (:inherit my/annotation-green)))
      "Face for NOTE keyword.")
    (defface hl-todo-face-deprecated
      '((t (:inherit my/annotation-cyan)))
      "Face for DEPRECATED keyword.")
    (setq hl-todo-keyword-faces
          `(("TODO" . 'hl-todo-face-todo)
            ("FIXME" . 'hl-todo-face-fixme)
            ("BLOCKED" . 'hl-todo-face-blocked)
            ("CANC" . 'hl-todo-face-canc)
            ("HACK" . 'hl-todo-face-hack)
            ("NEXT" . 'hl-todo-face-next)
            ("REVIEW" . 'hl-todo-face-review)
            ("NOTE" . 'hl-todo-face-note)
            ("DONE" . 'hl-todo-face-note)
            ("DEPRECATED" . 'hl-todo-face-deprecated))))

  ;; (add-hook 'enable-theme-functions #'my/setup-hl-todo-faces)
  (advice-add 'load-theme :after #'my/setup-hl-todo-faces)

  )

;; NOTE space tree
(use-package space-tree
  :ensure t)

(require 'server)
(unless (server-running-p)
  (server-start))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("9b12edc952af2524c8ac0ac8027d1ff674bd0c2543549ca8949ab5de8b9fcf1b"
     "09649a15dc97e2051e6e84a577bb36961fb72227b538528191ee8530dedb514c"
     "9562b28d7d6098fdc8b9d79522b8fdfd4fb54c081317be3f1753132035c02c06"
     "0e07352f2eceacffcc69753666213790c6383028ee8871ded0bf54cf80d9ed6b"
     "a2f35d97ab650496a6ebb0bcfc158eb2141f3e6529c3bc8773e9a404325bcb37"
     "5516001c13a43f1f5be2d7df8035445f8d7c73179f637e40c1503afb184d98f2"
     "69ad4071c7b2d91543fddd9030816404ff22e46f7207549319ce484e23082dee"
     "9ac11c78f208abf58e5b313a33147cbf209ad9dc9cb169bf82464b043b45ad7a"
     "3d9df5511048d0815b1ccc2204cc739117c1a458be92fb26c03451149a1b1c11"
     "296da7c17c698e963c79b985c6822db0b627f51474c161d82853d2cb1b90afb0"
     "2c7dc80264de0ba9409d4ebb3c7b31cf8e4982015066174c786f16a672db71b2"
     "22faff66975354a3dd145ae13934758d45930ad09cbbe8bd1ed74224e4aa5684"
     default))
 '(helm-minibuffer-history-key "M-p"))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
)

(load (expand-file-name "agent-shell-prose-mode.el"
                        (file-name-directory load-file-name))
      nil t)
