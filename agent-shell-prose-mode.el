;;; agent-shell-prose-mode.el --- Org's prose font in Agent Shell -*- lexical-binding: t; -*-

(require 'seq)

(defvar agent-shell-markdown-render-function)
(declare-function agent-shell--prompt-input-start "agent-shell-prompt")
(declare-function agent-shell-markdown--watermark-start "agent-shell-markdown")

(defface agent-shell-prose
  '((t :family "Arimo Nerd Font" :height 0.95))
  "Use the Org prose font at 95% of the surrounding text size."
  :group 'agent-shell)

(defun agent-shell-prose--text-p (pos draft)
  "Return non-nil for conversation text at POS, given the live DRAFT start."
  (let ((faces (ensure-list (get-text-property pos 'font-lock-face))))
    (or (and draft (>= pos draft))
        (seq-intersection faces '(comint-highlight-input agent-shell-input))
        (and (eq (get-text-property pos 'agent-shell-ui-section) 'body)
             (string-match-p
              (rx "-agent_" (or "message" "thought") "_chunk" string-end)
              (or (alist-get :qualified-id (get-text-property pos 'agent-shell-ui-state)) ""))
             (not (or (get-text-property pos 'agent-shell-markdown-source-block-rendered)
                      (get-text-property pos 'agent-shell-markdown-table-source)
                      (seq-intersection faces '(agent-shell-markdown-inline-code
                                                agent-shell-markdown-list-marker))))))))

(defun agent-shell-prose--fontify (beg end)
  "Apply the prose face to conversation text between BEG and END."
  (remove-overlays beg end 'category 'agent-shell-prose)
  (let ((draft (save-restriction (widen) (agent-shell--prompt-input-start)))
        (pos beg))
    (while (< pos end)
      (let ((start pos)
            (prose (agent-shell-prose--text-p pos draft)))
        (setq pos (next-property-change pos nil end))
        (when prose
          (while (and (< pos end) (agent-shell-prose--text-p pos draft))
            (setq pos (next-property-change pos nil end)))
          (let ((overlay (make-overlay start pos nil t)))
            (overlay-put overlay 'category 'agent-shell-prose)
            ;; The input-row background overlay also inherits the default font.
            (overlay-put overlay 'priority 1)
            (overlay-put overlay 'face 'agent-shell-prose)
            (overlay-put overlay 'evaporate t)))))))

(defun agent-shell-prose--render (render &rest args)
  "Style newly rendered Markdown, which Agent Shell marks as already fontified."
  (let ((beg (agent-shell-markdown--watermark-start)))
    (prog1 (apply render args)
      (agent-shell-prose--fontify (min beg (point-max)) (point-max)))))

(define-minor-mode agent-shell-prose-mode
  "Toggle the Org prose font for conversation text in this Agent Shell buffer."
  :lighter nil
  (if agent-shell-prose-mode
      (progn
        (unless (derived-mode-p 'agent-shell-mode)
          (setq agent-shell-prose-mode nil)
          (user-error "Open an Agent Shell buffer first"))
        (add-hook 'jit-lock-functions #'agent-shell-prose--fontify 90 t)
        (add-function :around (local 'agent-shell-markdown-render-function)
                      #'agent-shell-prose--render))
    (remove-hook 'jit-lock-functions #'agent-shell-prose--fontify t)
    (remove-function (local 'agent-shell-markdown-render-function)
                     #'agent-shell-prose--render))
  (save-restriction
    (widen)
    (if agent-shell-prose-mode
        (agent-shell-prose--fontify (point-min) (point-max))
      (remove-overlays (point-min) (point-max) 'category 'agent-shell-prose))))

(add-hook 'agent-shell-mode-hook #'agent-shell-prose-mode)

(provide 'agent-shell-prose-mode)
;;; agent-shell-prose-mode.el ends here
