;; --------------------------------------------------------------------------------------------
;; Startup related
;; --------------------------------------------------------------------------------------------
(setq gc-cons-threshold (* 50 1000 1000))
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1000 1000))))

(setq inhibit-startup-message t)
(setq initial-scratch-message nil)
(add-to-list 'initial-frame-alist '(fullscreen . maximized))
(add-to-list 'default-frame-alist '(fullscreen . maximized))
(customize-set-variable 'initial-major-mode 'fundamental-mode)

(add-hook 'emacs-startup-hook
	  (lambda ()
	    (message "Emacs ready in %s with %d garbage collection."
		     (format "%.2f seconds"
			     (float-time
			      (time-subtract after-init-time before-init-time)))
		     gcs-done)))

;; --------------------------------------------------------------------------------------------
;; User Interface and Font
;; --------------------------------------------------------------------------------------------

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(blink-cursor-mode -1)
(global-display-line-numbers-mode 1)
(global-tab-line-mode -1)
(tab-bar-mode 1)

(setq-default truncate-lines 1)
(setq hscroll-step 1)
(setq hscroll-margin 2)

(add-to-list 'default-frame-alist '(font . "DepartureMono Nerd Font-10"))
(setq inhibit-compacting-font-caches t)

;; --------------------------------------------------------------------------------------------
;; Quality of Life
;; --------------------------------------------------------------------------------------------

(setq desktop-load-locked-desktop 'check-pid)
(desktop-save-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)

(setq auto-revert-check-vc-info t)
(global-auto-revert-mode 1)

(electric-pair-mode 1)
(setq use-short-answers t)
(delete-selection-mode 1)

(setq make-backup-files nil
      auto-save-default nil
      create-lockfiles nil)

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

(setq-default indent-tabs-mode nil)
(setq-default tab-width 2)
(setq-default standard-indent 2)
(setq-default tab-stop-list (number-sequence 2 120 2))

(setq-default c-basic-offset 2
              python-indent-offset 2)

;; --------------------------------------------------------------------------------------------
;; Packages Configurations
;; --------------------------------------------------------------------------------------------

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(require 'use-package)
(setq use-package-always-ensure t)

;; --------------------------------------------------------------------------------------------
;; Packages and Configurations for "PROGRAMMING"
;; --------------------------------------------------------------------------------------------

(add-hook 'prog-mode-hook #'flymake-mode)

(use-package eglot
  :ensure nil
  :custom
  (eglot-autoshutdown t)
  :bind
  (("C-c e" . eglot)
   :map eglot-mode-map
   ("C-c a" . eglot-code-actions)
   ("C-c r" . eglot-rename)
   ("C-c f" . eglot-format-buffer)
   ("C-c q" . eglot-shutdown)))

;; Compilation and Eshell
(setq compilation-scroll-output 'first-error)
(setq compilation-save-buffers-predicate 'ignore)
(setq compilation-always-kill t)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)
(global-set-key (kbd "<f5>") #'project-compile)
(global-set-key (kbd "<f6>") #'recompile)
(global-set-key (kbd "C-c t") #'eshell)

(add-to-list 'display-buffer-alist
             '("\\*\\(eshell\\|compilation\\)\\*"
               (display-buffer-in-side-window)
               (side . bottom)
               (slot . 0)
               (window-height . 0.3)
               (window-parameters . ((no-delete-other-windows . t)))))

(use-package c-ts-mode
  :ensure nil
  :custom
  (c-ts-mode-indent-offset 2)
  (c-ts-mode-indent-style 'k&r)
  (treesit-font-lock-level 4)
  :init
(setq treesit-language-source-alist
        '((c "https://github.com/tree-sitter/tree-sitter-c" "v0.23.4")
          (cpp "https://github.com/tree-sitter/tree-sitter-cpp" "v0.23.4")))
  (add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode))
  (add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode))
  (add-to-list 'major-mode-remap-alist '(c-or-c++-mode . c-or-c++-ts-mode)))

;; --------------------------------------------------------------------------------------------
;; Packages and Configurations for "VISUALS" 
;; --------------------------------------------------------------------------------------------

(use-package tao-theme
  :config
  (load-theme 'tao-yin t))

(use-package which-key
  :init
  (which-key-mode)
  (which-key-setup-minibuffer))

(use-package treemacs
  :init
  (setq treemacs-no-png-images t)
  :bind
  ("<f8>" . treemacs))

(use-package indent-bars
  :hook (prog-mode . indent-bars-mode)
  :custom
  (indent-bars-prefer-character t)
  (indent-bars-no-stipple-char ?╎)
  (indent-bars-color '("#333333" :face-bg nil :blend 1.0))
  (indent-bars-highlight-current-depth '(:color "#999999" :blend 1.0))
  (indent-bars-color-by-depth nil)
  (indent-bars-display-on-blank-lines t))

;; --------------------------------------------------------------------------------------------
;; Packages and Configurations for "COMPLETIONS"
;; --------------------------------------------------------------------------------------------

(use-package vertico
  :init
  (vertico-mode)
  :custom
  (vertico-resize t)
  :config
  (require 'vertico-multiform)
  (setq vertico-multiform-categories
	'((embark-keybinding grid)
	  (t reverse)))
  (vertico-multiform-mode))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t))

(use-package consult
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :bind (
	 ;; Search bindings using M-s
	 ("M-s b" . consult-buffer)
	 ("M-s p b" . consult-project-buffer)
	 ("M-s d" . consult-find)
         ("M-s g" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
	 ;; Go-To bindings using  M-g
	 ("M-g m" . consult-mark)
	 ("M-g k" . consult-global-mark)
	 ("M-g e" . consult-compile-error)
         ("M-g r" . consult-grep-match)
         ("M-g f" . consult-flymake)
         ("M-g g" . consult-goto-line)
         ("M-g o" . consult-outline))
  :config
  (consult-customize
   :preview-key '(:debounce 0.4 any)))

(use-package embark
  :bind
  (("C-," . embark-act)
   ("C-." . embark-dwim)))

(use-package embark-consult)

(use-package corfu
  :init
  (global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 2)
  (corfu-quit-no-match 'separator)
  :config
  (keymap-unset corfu-map "RET"))

(use-package cape
  :init
  (setq dabbrev-case-replace nil)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90)
  (add-hook 'completion-at-point-functions #'cape-file 90)
  :hook
  (emacs-lisp-mode . (lambda ()
		   (add-hook 'completion-at-point-functions #'cape-elisp-symbol 90 t)))
  (prog-mode . (lambda ()
		 (add-hook 'completion-at-point-functions #'cape-keyword 90 t))))

(use-package tempel
  :bind
  (("M-+" . tempel-complete)
   ("M-*" . tempel-insert)))

;; --------------------------------------------------------------------------------------------
;; Packages and Configurations for "GIT"
;; --------------------------------------------------------------------------------------------

(use-package magit)

(use-package diff-hl
  :demand t
  :hook
  ((magit-pre-refresh . diff-hl-magit-pre-refresh)
   (magit-post-refresh . diff-hl-magit-post-refresh)
   (dired-mode . diff-hl-dired-mode))
  :config
  (global-diff-hl-mode)
  (diff-hl-margin-mode)
  (diff-hl-flydiff-mode))

;; --------------------------------------------------------------------------------------------
;; Packages and Configurations for "ORG-MODE"
;; --------------------------------------------------------------------------------------------

(defun my/org-mode-setup-fonts ()
  "Force MSW98UI for Org prose and DepartureMono for code/tables/blocks."
  (setq-local cursor-type 'bar)
  (face-remap-add-relative 'default :family "MSW98UI" :height 120)
  (face-remap-add-relative 'variable-pitch :family "MSW98UI" :height 120)
  
  (dolist (face '((org-level-1 . 2.0)
                  (org-level-2 . 1.75)
                  (org-level-3 . 1.55)
                  (org-level-4 . 1.35)
                  (org-level-5 . 1.15)))
    (face-remap-add-relative (car face) :family "MSW98UI" :weight 'bold :height (cdr face)))
  
  (dolist (face '(org-block
                  org-block-begin-line
                  org-block-end-line
                  org-code
                  org-verbatim
                  org-table
                  org-meta-line
                  org-property-value
                  org-special-keyword
                  org-document-info-keyword
                  org-indent
                  org-checkbox
                  line-number
                  line-number-current-line))
    (face-remap-add-relative face :family "DepartureMono Nerd Font" :height 100)))
(add-hook 'org-mode-hook #'my/org-mode-setup-fonts)

(defun my/update-cursor-blink ()
  "Enable blink-cursor-mode only when the current buffer is in org-mode."
  (if (derived-mode-p 'org-mode)
      (blink-cursor-mode 1)
    (blink-cursor-mode -1)))
(add-hook 'window-state-change-hook #'my/update-cursor-blink)

(use-package org
  :ensure nil
  :hook
  ((org-mode . visual-line-mode)
   (org-mode . (lambda() (display-line-numbers-mode 0))))
  :custom
  (org-startup-indented t)
  (org-hide-emphasis-markers t)
  (org-ellipsis " ")
  )

(use-package org-appear
  :hook
  (org-mode . org-appear-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)
  (org-appear-autosubmarkers t)
  (org-appear-autokeywords t))

(use-package org-modern
  :hook
  ((org-mode . org-modern-mode)
   (org-agenda-finalize . org-modern-agenda))
  :custom
  (org-modern-keyword nil)
  (org-modern-block-fringe nil)
  (org-modern-checkbox nil)  
  (org-modern-fold-stars '(("▷" . "▽") ("▷" . "▽") ("▷" . "▽") ("▷" . "▽") ("▷" . "▽"))))

(use-package org-transclusion
  :bind
  (("<f9>" . org-transclusion-mode)
   ("C-<f9>" . org-transclusion-add)
   ("S-<f9>" . org-transclusion-transient-menu)))

;;; init.el ends here
