;; Enable the native package manager
(setq gnutls-algorithm-priority "NORMAL:-VERS-TLS1.3")
(setq package-check-signature nil)
(require 'package)

;; Force HTTP instead of HTTPS to bypass GnuTLS hangs entirely
(setq package-archives
      '(("gnu" . "http://elpa.gnu.org/packages/")
        ("melpa" . "http://melpa.org/packages/")))

;; Disable strict TLS checks just in case Emacs still tries to verify
(setq gnutls-verify-error nil)
(setq tls-checktrust nil)

(package-initialize)

;; Ensure ~/.local/bin is in PATH and exec-path for language servers
(add-to-list 'exec-path (expand-file-name "~/.local/bin"))
(setenv "PATH" (concat (expand-file-name "~/.local/bin") ":" (getenv "PATH")))

;; VSCode-like C-x/C-c/C-v/C-z copy/cut/paste/undo
(cua-mode 1)
;; Typing replaces selection, like VSCode
(delete-selection-mode 1)
;; Close current tab like VSCode's Ctrl+W
(global-set-key (kbd "C-w") 'kill-this-buffer)
;; Always show line numbers
(global-display-line-numbers-mode 1)

;; Install and configure our essential packages
(use-package vertico
  :ensure t
  :init
  (vertico-mode 1))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package consult
  :ensure t
  :bind
  (("C-s" . consult-line)
   ("C-x b" . consult-buffer)
   ("M-y" . consult-yank-pop)))

(use-package apheleia
  :ensure t
  :config
  (apheleia-global-mode 1)
  ;; Use prettier for JSON, YAML, Markdown, CSS, JS, TS, etc.
  (setf (alist-get 'json-mode apheleia-formatters)
        '(prettier "--parser" "json"))
  (setf (alist-get 'yaml-mode apheleia-formatters)
        '(prettier "--parser" "yaml"))
  (setf (alist-get 'yaml-ts-mode apheleia-formatters)
        '(prettier "--parser" "yaml")))

(use-package ef-themes
  :ensure t
  :config
  (load-theme 'ef-night t))        ;; true black background, very dark

;; Tabs like VSCode's open-files bar
(global-tab-line-mode 1)
;; Highlight current line
(global-hl-line-mode 1)
;; Show matching parens
(show-paren-mode 1)
;; Smooth scrolling
(setq scroll-margin 5
      scroll-conservatively 100000
      scroll-preserve-screen-position 1)

;; Trackpad / mouse scrolling in terminal (tmux)
(unless (display-graphic-p)
  (xterm-mouse-mode 1)
  (global-set-key (kbd "<mouse-4>") 'scroll-down-line)
  (global-set-key (kbd "<mouse-5>") 'scroll-up-line)
  (global-set-key (kbd "<wheel-up>") 'scroll-down-line)
  (global-set-key (kbd "<wheel-down>") 'scroll-up-line))
;; y/n instead of yes/no
(defalias 'yes-or-no-p 'y-or-n-p)
;; Recent files
(recentf-mode 1)
(setq recentf-max-saved-items 100)

(use-package which-key
  :ensure t
  :config
  (which-key-mode 1))

(use-package magit
  :ensure t)

(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)                 ;; Enable auto completion (like VS Code)
  (corfu-quit-no-match t)        ;; Quit if there is no match
  :init
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1))      ;; Shows documentation in a popup like VS Code

;; --- IDE Features (VS Code like) ---

;; Treemacs: A file explorer sidebar similar to VS Code
(use-package treemacs
  :ensure t
  :bind
  (:map global-map
        ("M-0"       . treemacs-select-window)
        ("C-x t 1"   . treemacs-delete-other-windows)
        ("C-x t t"   . treemacs)
        ("C-x t B"   . treemacs-bookmark)
        ("C-x t C-t" . treemacs-find-file)
        ("C-x t M-t" . treemacs-find-tag)))

(use-package treemacs-magit
  :ensure t
  :after (treemacs magit))

;; Projectile: Project management
(use-package projectile
  :ensure t
  :init
  (projectile-mode +1)
  :bind (:map projectile-mode-map
              ("C-c p" . projectile-command-map)))

;; Eglot: Built-in LSP client (similar to VS Code's intellisense)
;; Automatically enable Eglot for our target languages
(use-package eglot
  :ensure nil ; built-in to Emacs 29+
  :hook
  ((c-mode . eglot-ensure)
   (c++-mode . eglot-ensure)
   (kotlin-mode . eglot-ensure)
   (swift-mode . eglot-ensure))
  :config
  ;; Optionally customize eglot here
  (setq eglot-autoshutdown t)) ; Shut down the language server when killing the last buffer

;; --- Language specific plugins ---

;; C/C++ (built-in, just need eglot to hook into it, which is done above)

;; Kotlin
(use-package kotlin-mode
  :ensure t)

;; Swift
(use-package swift-mode
  :ensure t)

;; Android development
;; `android-mode` provides convenient functions for building and running via gradle/adb.
(use-package android-mode
  :ensure t
  :config
  (setq android-mode-sdk-dir "~/Android/Sdk")) ; Set this to your actual SDK path

;; JSON — syntax highlighting + tree-sitter (if using emacs 29+)
(use-package json-mode
  :ensure t)

;; YAML
(use-package yaml-mode
  :ensure t)

;; Markdown (syntax highlighting, preview, gfm support)
(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . gfm-mode)
  :config
  (setq markdown-fontify-code-blocks-natively t))

;; --- Automatic Building ---
;; You can use Emacs' built-in `compile` command. 
;; Here we bind it to a familiar key, like F5, which will prompt for a build command,
;; or run the last build command without asking if we use `recompile`.
(global-set-key (kbd "<f5>") 'compile)
(global-set-key (kbd "C-<f5>") 'recompile)

;; If you want automatic building on save:
(defun my-auto-compile-on-save ()
  "Compile the project automatically when saving a file."
  (add-hook 'after-save-hook
            (lambda ()
              (let ((compilation-read-command nil))
                (recompile)))
            nil t))

;; You can enable compile-on-save for specific languages by uncommenting the below:
;; (add-hook 'c++-mode-hook 'my-auto-compile-on-save)
;; (add-hook 'kotlin-mode-hook 'my-auto-compile-on-save)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(yaml-mode json-mode ef-themes apheleia consult orderless corfu magit which-key marginalia vertico)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
