;; -*- lexical-binding: t; no-byte-compile: t; -*-
(setq gc-cons-threshold most-positive-fixnum)

;; Keep caches and session files in a writable directory.
(require 'xdg)
(setq user-emacs-directory
      (file-name-as-directory (expand-file-name "emacs" (xdg-state-home))))
(make-directory user-emacs-directory t)

;; Twist provides packages and autoloads before the user's init is loaded.
(setq package-enable-at-startup nil)
(setq use-package-ensure-function 'ignore)

(setq auto-window-vscroll nil)
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(setq frame-inhibit-implied-resize t)
(setq frame-resize-pixelwise t)
(setq inhibit-x-resources t)

(add-hook 'emacs-startup-hook
          `(lambda ()
             (setq file-name-handler-alist ',file-name-handler-alist))
          99)
(setq file-name-handler-alist nil)

(setq debug-on-error nil)

;; NOTE lsp booster
(setenv "LSP_USE_PLISTS" "true")
