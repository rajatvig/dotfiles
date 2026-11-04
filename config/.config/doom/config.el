;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets.
(setq user-full-name "Rajat Vig"
  user-mail-address "rajat.vig@gmail.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom. Here
;; are the three important ones:
;;
;; + `doom-font'
;; + `doom-variable-pitch-font'
;; + `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;;
;; They all accept either a font-spec, font string ("Input Mono-12"), or xlfd
;; font string. You generally only need these two:
(setq doom-font (font-spec :family "Iosevka" :size 11))

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'catppuccin)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/.config/org/")

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

(super-save-mode +1)

(setq super-save-auto-save-when-idle t)
(setq projectile-enable-caching t)
(setq auto-save-default nil)

(setq
  evil-vsplit-window-right t
  evil-split-window-below t
  )

(defadvice! prompt-for-buffer (&rest _)
  :after '(evil-window-split evil-window-vsplit)
  (+ivy/switch-buffer))

(setq +ivy-buffer-preview t)

(setq-default history-length 1000)
(setq-default prescient-history-length 1000)
(setq-default major-mode 'org-mode)

(global-set-key (kbd "A-/") 'hippie-expand)
(global-set-key (kbd "<M-left>") 'move-beginning-of-line)
(global-set-key (kbd "<M-right>") 'move-end-of-line)
(global-set-key (kbd "<A-up>") 'backward-sentence)
(global-set-key (kbd "<A-down>") 'forward-sentence)
(global-set-key (kbd "<A-right>") 'forward-sexp)
(global-set-key (kbd "<A-left>") 'backward-sexp)
(global-set-key (kbd "<A-backspace>") 'backward-kill-sexp)
(global-set-key (kbd "C-c c") 'claude-code-command-map)

(add-hook 'prog-mode-hook 'rainbow-delimiters-mode)
(add-hook 'prog-mode-hook 'rainbow-mode)
(add-hook 'terraform-mode-hook 'terraform-format-on-save-mode)
(add-hook 'org-mode-hook 'turn-on-flyspell)
(add-hook 'after-init-hook #'global-mise-mode)

                                        ; (add-to-list 'auto-mode-alist (cons "\\.kt\\'" 'kotlin-mode))
                                        ; (add-to-list 'auto-mode-alist (cons "\\.kts\\'" 'kotlin-mode))
(add-to-list 'auto-mode-alist (cons "\\.libsonnet\\'" 'jsonnet-mode))
(add-to-list 'auto-mode-alist (cons "WORKSPACE\\'" 'bazel-build-mode))
(add-to-list 'auto-mode-alist (cons "BUILD\\'" 'bazel-build-mode))
(add-to-list 'auto-mode-alist (cons "Jenkinsfile\\'" 'groovy-mode))
(add-to-list 'auto-mode-alist (cons "\\.gradle\\'" 'groovy-mode))
(add-to-list 'auto-mode-alist (cons "\\.adoc\\'" 'adoc-mode))
(add-to-list 'auto-mode-alist (cons "\\.txt\\'" 'adoc-mode))
(add-to-list 'auto-mode-alist (cons "\\.rego\\'" 'rego-mode))
(add-to-list 'auto-mode-alist (cons "\\.fish\\'" 'fish-mode))

(use-package! ox-gfm :after org)

(use-package magit-delta
  :hook (magit-mode . magit-delta-mode))

(require 'mise)
(add-hook 'after-init-hook #'global-mise-mode)
