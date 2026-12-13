;;; init.el -*- lexical-binding: t -*-

;; don't pop up a *Warnings* buffer for native-compile noise from packages
(setq native-comp-async-report-warnings-errors 'silent)

;; melpa -- set up first so packages below can be installed
(require 'package)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(go-mode flymake-shellcheck helm-projectile helm projectile blacken dired-subtree smart-compile flycheck elpy company slime magit bpftrace-mode cuda-mode elf-mode poke-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;; install anything missing (e.g. on a fresh machine)
(let ((missing (seq-remove #'package-installed-p
                           (cons 'use-package package-selected-packages))))
  (when missing
    (package-refresh-contents)
    (dolist (pkg missing)
      (package-install pkg t))))

(load-theme 'wombat t)
;; in a terminal, use the terminal's own background instead of wombat's
(defun my/tty-use-terminal-bg (&optional frame)
  (unless (display-graphic-p frame)
    (set-face-background 'default "unspecified-bg" frame)))
(add-hook 'window-setup-hook #'my/tty-use-terminal-bg)
(add-hook 'after-make-frame-functions #'my/tty-use-terminal-bg)

;; Some terminals (e.g. rex) send modified keys as CSI u sequences,
;; e.g. C-m as ESC [ 109 ; 5 u. Teach Emacs to decode them.
(defun my/decode-csi-u ()
  (let ((mods '((2 shift) (3 meta) (4 shift meta) (5 control)
                (6 shift control) (7 meta control) (8 shift meta control))))
    (dolist (c (append '(9 13 27 127) (number-sequence 32 126)))
      (dolist (m mods)
        (define-key input-decode-map (format "\e[%d;%du" c (car m))
                    (vector (event-convert-list (append (cdr m) (list c)))))))))
(add-hook 'tty-setup-hook #'my/decode-csi-u)
;; open in fullscreen
(set-frame-parameter nil 'fullscreen 'fullboth)
(when (eq system-type 'darwin)
  (setq mac-command-modifier 'meta))
(setq inhibit-startup-screen t)
(defalias 'yes-or-no-p 'y-or-n-p)
(when (version<= "26.0.50" emacs-version )
  (global-display-line-numbers-mode))

(global-set-key (kbd "C-x C-b") 'ibuffer)

(require 'ansi-color)
(add-hook 'compilation-filter-hook 'ansi-color-compilation-filter)

;; allow tab to expand a subtree
(use-package dired-subtree :ensure t
  :after dired
  :config
  (bind-key "<tab>" #'dired-subtree-toggle dired-mode-map)
  (bind-key "<backtab>" #'dired-subtree-cycle dired-mode-map))

(require 'helm)

;; Bindings (from Steve Yegge)
(global-set-key "\C-x\C-m" 'helm-M-x)
(global-set-key (kbd "C-x m") 'helm-M-x)
(global-set-key "\C-w" 'backward-kill-word)
(global-set-key "\C-x\C-k" 'kill-region)
(global-set-key (kbd "C-c m") 'smart-compile)

(setq inferior-lisp-program
      (or (executable-find "sbcl")
          (and (file-executable-p "/opt/homebrew/bin/sbcl") "/opt/homebrew/bin/sbcl")
          "sbcl"))

;; python
(use-package elpy
  :ensure t
  :init
  (elpy-enable)
  (setenv "WORKON_HOME" "~/.pyenv/versions/")
  )

(setq python-shell-interpreter "ipython"
      python-shell-interpreter-args "-i --simple-prompt")
;; Use IPython for REPL
(setq python-shell-completion-native-disabled-interpreters '("ipython"))
(add-hook 'elpy-mode-hook (lambda ()
                            (add-hook 'before-save-hook
                                      'elpy-black-fix-code nil t)))
(setq blacken-line-length 79)

;; Enable Flycheck
(when (require 'flycheck nil t)
  (setq elpy-modules (delq 'elpy-module-flymake elpy-modules))
  (add-hook 'elpy-mode-hook 'flycheck-mode))

(use-package flymake-shellcheck
  :commands flymake-shellcheck-load
  :init
  (add-hook 'sh-mode-hook 'flymake-shellcheck-load))

;; `a` to replace current buffer in dired instead of creating a new buffer when opening a new directory
(put 'dired-find-alternate-file 'disabled nil)

(projectile-mode +1)
(define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)
