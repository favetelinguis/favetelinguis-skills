;;; early-init.el --- Early init -*- lexical-binding: t; -*-

;; Elpaca manages packages, so keep package.el from activating anything.
(setq package-enable-at-startup nil)

;; Defer garbage collection during startup, then restore a sane threshold.
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

;; Log async native-compilation warnings instead of popping up *Warnings*.
(setq native-comp-async-report-warnings-errors 'silent)

;; Keep the eln-cache beside this configuration.
(when (fboundp 'startup-redirect-eln-cache)
  (startup-redirect-eln-cache
   (expand-file-name "eln-cache/" user-emacs-directory)))

;;;; Disable menu bar
;; Set in default-frame-alist before the first frame exists.
(push '(menu-bar-lines . 0) default-frame-alist)
(setq menu-bar-mode nil)

;; No startup screen, splash or echo-area advertisement.
(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name
      initial-scratch-message nil)

;; Start in a minimal major mode; Emacs 31 would otherwise load Lisp mode.
(setq initial-major-mode 'fundamental-mode)
