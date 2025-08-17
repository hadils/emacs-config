(setq package-enable-at-startup nil)

(setq select-enable-clipboard t)
(setq select-enable-primary t)

(let ((bootstrap-file
	(expand-file-name "straight/repos/straight.el/bootstrap.el" user-emacs-directory))
      (bootstrap-version 6))
 (unless (file-exists-p bootstrap-file)
   (with-current-buffer
	(url-retrieve-synchronously
	 "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
	 'silent 'inhibit-cookies)
     (goto-char (point-max))
     (eval-print-last-sexp)))
 (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)
(setq straight-use-package-by-default t)


(require 'package)

;; Nice macro for updating lists in place.
(defmacro append-to-list (target suffix)
 "Append SUFFIX to TARGET in place."
 `(setq ,target (append ,target ,suffix)))

;; Set up emacs package archives with 'package
(append-to-list package-archives
               '(("melpa" . "http://melpa.org/packages/") ;; Main package archive
                 ("melpa-stable" . "http://stable.melpa.org/packages/") ;; Some packages might only do stable releases?
                 ("org-elpa" . "https://orgmode.org/elpa/"))) ;; Org packages, I don't use org but seems like a harmless default

(package-initialize)

;; Ensure use-package is present. From here on out, all packages are loaded
;; with use-package, a macro for importing and installing packages. Also, refresh the package archive on load so we can pull the latest packages.
(unless (package-installed-p 'use-package)
 (package-refresh-contents)
 (package-install 'use-package))

(require 'use-package)
(setq
use-package-always-ensure t ;; Makes sure to download new packages if they aren't already downloaded
use-package-verbose t) ;; Package install logging. Packages break, it's nice to know why.

;; Slurp environment variables from the shell.
;; a.k.a. The Most Asked Question On r/emacs
(use-package exec-path-from-shell
 :config
 (exec-path-from-shell-initialize))

(use-package doom-themes
 :init
 (load-theme 'doom-one))

(defun copy-from-osx ()
 (shell-command-to-string "pbpaste"))

(defun paste-to-osx (text &optional push)
 (let ((process-connection-type nil))
   (let ((proc (start-process "pbcopy" "*Messages*" "pbcopy")))
     (process-send-string proc text)
     (process-send-eof proc))))

(setq interprogram-cut-function 'paste-to-osx)
(setq interprogram-paste-function 'copy-from-osx)


;; Any Customize-based settings should live in custom.el, not here.
(setq custom-file "~/.emacs.d/custom.el") ;; Without this emacs will dump generated custom settings in this file. No bueno.
(load custom-file 'noerror)

;;; OS specific config
(defconst *is-a-mac* (eq system-type 'darwin))
(defconst *is-a-linux* (eq system-type 'gnu/linux))

;; Emacs feels like it's developed with linux in mind, here are some mac UX improvments
(when *is-a-mac*
;;  (setq mac-command-modifier 'meta)
;;  (setq mac-option-modifier 'none)
 (setq default-input-method "MacOSX"))

;; Some linux love, too
(when *is-a-linux*
 (setq x-super-keysym 'meta))

;; Fullscreen by default, as early as possible. This tiny window is not enough
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;; Make M-x and other mini-buffers sortable, filterable
(use-package ivy
 :init
 (ivy-mode 1)
 (setq ivy-height 15
       ivy-use-virtual-buffers t
       ivy-use-selectable-prompt t))

(use-package counsel
 :after ivy
 :init
 (counsel-mode 1)
 :bind (:map ivy-minibuffer-map))

(straight-use-package 'ag)
(use-package ag)

(use-package which-key
 :config
 (which-key-mode +1))

(use-package orderless
 :custom
 (completion-styles '(orderless))
 (completion-category-defaults nil)
 (completion-category-overrids
  '((file (styles partial-completion)))))

(use-package vertico
 :init
 (vertico-mode +1))

(use-package marginalia
 :after vertico
 :init
 (marginalia-mode))

(use-package corfu
 :custom
 (corfu-auto t)
 (corfu-auto-prefix 2)
 (corfu-auto-delay 0.0)
 (corfu-min-width 20)
 (corfu-max-width 80)
 (corfu-count 14)
 (corfu-scroll-margin 4)
 (corfu-deselect 'prompt)
 :init
 (global-corfu-mode))

(use-package cape
 :init
 (add-to-list 'completion-at-point-functions #'cape-file)
 (add-to-list 'completion-at-point-functions #'cape-dabbrev)
 (add-to-list 'completion-at-point-functions #'cape-keyword))

(defun corfu-enable-in-minibuffer ()
 "Enable corfu in the minibuffer if vertico is not active."
 (unless (bound-and-true-p vertico--input)
   (setq-local corfu-auto nil)
   (corfu-mode 1)))

(add-hook 'minibuffer-setup-hook #'corfu-enable-in-minibuffer)


;; Flycheck is the newer version of flymake and is needed to make lsp-mode not freak out.
(use-package flycheck
 :config
 (add-hook 'prog-mode-hook 'flycheck-mode) ;; always lint my code
 (add-hook 'after-init-hook #'global-flycheck-mode))

;; Package for interacting with language servers
(use-package lsp-mode
 :commands lsp
 :hook ((go-ts-mode . lsp))
 :config
 (setq lsp-prefer-flymake nil
       lsp-headerline-breadcrumb-mode nil))

(use-package lsp-ui
 :commands lsp-ui-mode)


(setq lsp-go-use-gopls t)
(setq lsp-prefer-capf t) ;; Use completion-at-point-functions


(setq treesit-extra-load-path '("~/.emacs.d/tree-sitter/tree-sitter-go"))

;; Tree-sitter setup
(use-package treesit-auto
 :config
 (setq treesit-auto-install 'prompt)
 (global-treesit-auto-mode))

;; Go mode remap to go-ts-mode
(add-to-list 'major-mode-remap-alist
            '(go-mode . go-ts-mode))

(use-package dape
 :straight t)  

(straight-use-package 'page-break-lines)
(require 'page-break-lines)

(set-frame-font "FiraCode Nerd Font" nil t)

(straight-use-package 'ligature)
(require 'ligature)
(use-package ligature
 :load-path "path-to-ligature-repo"
 :config
 ;; Enable the "www" ligature in every possible major mode
 (ligature-set-ligatures 't '("www"))
 ;; Enable traditional ligature support in eww-mode, if the
 ;; `variable-pitch' face supports it
 (ligature-set-ligatures 'eww-mode '("ff" "fi" "ffi"))
 ;; Enable all Cascadia and Fira Code ligatures in programming modes
 (ligature-set-ligatures 'prog-mode
                       '(;; == === ==== => =| =>>=>=|=>==>> ==< =/=//=// =~
                         ;; =:= =!=
                         ("=" (rx (+ (or ">" "<" "|" "/" "~" ":" "!" "="))))
                         ;; ;; ;;;
                         (";" (rx (+ ";")))
                         ;; && &&&
                         ("&" (rx (+ "&")))
                         ;; !! !!! !. !: !!. != !== !~
                         ("!" (rx (+ (or "=" "!" "\." ":" "~"))))
                         ;; ?? ??? ?:  ?=  ?.
                         ("?" (rx (or ":" "=" "\." (+ "?"))))
                         ;; %% %%%
                         ("%" (rx (+ "%")))
                         ;; |> ||> |||> ||||> |] |} || ||| |-> ||-||
                         ;; |->>-||-<<-| |- |== ||=||
                         ;; |==>>==<<==<=>==//==/=!==:===>
                         ("|" (rx (+ (or ">" "<" "|" "/" ":" "!" "}" "\]"
                                         "-" "=" ))))
                         ;; \\ \\\ \/
                         ("\\" (rx (or "/" (+ "\\"))))
                         ;; ++ +++ ++++ +>
                         ("+" (rx (or ">" (+ "+"))))
                         ;; :: ::: :::: :> :< := :// ::=
                         (":" (rx (or ">" "<" "=" "//" ":=" (+ ":"))))
                         ;; // /// //// /\ /* /> /===:===!=//===>>==>==/
                         ("/" (rx (+ (or ">"  "<" "|" "/" "\\" "\*" ":" "!"
                                         "="))))
                         ;; .. ... .... .= .- .? ..= ..<
                         ("\." (rx (or "=" "-" "\?" "\.=" "\.<" (+ "\."))))
                         ;; -- --- ---- -~ -> ->> -| -|->-->>->--<<-|
                         ("-" (rx (+ (or ">" "<" "|" "~" "-"))))
                         ;; *> */ *)  ** *** ****
                         ("*" (rx (or ">" "/" ")" (+ "*"))))
                         ;; www wwww
                         ("w" (rx (+ "w")))
                         ;; <> <!-- <|> <: <~ <~> <~~ <+ <* <$ </  <+> <*>
                         ;; <$> </> <|  <||  <||| <|||| <- <-| <-<<-|-> <->>
                         ;; <<-> <= <=> <<==<<==>=|=>==/==//=!==:=>
                         ;; << <<< <<<<
                         ("<" (rx (+ (or "\+" "\*" "\$" "<" ">" ":" "~"  "!"
                                         "-"  "/" "|" "="))))
                         ;; >: >- >>- >--|-> >>-|-> >= >== >>== >=|=:=>>
                         ;; >> >>> >>>>
                         (">" (rx (+ (or ">" "<" "|" "/" ":" "=" "-"))))
                         ;; #: #= #! #( #? #[ #{ #_ #_( ## ### #####
                         ("#" (rx (or ":" "=" "!" "(" "\?" "\[" "{" "_(" "_"
                                      (+ "#"))))
                         ;; ~~ ~~~ ~=  ~-  ~@ ~> ~~>
                         ("~" (rx (or ">" "=" "-" "@" "~>" (+ "~"))))
                         ;; __ ___ ____ _|_ __|____|_
                         ("_" (rx (+ (or "_" "|"))))
                         ;; Fira code: 0xFF 0x12
                         ("0" (rx (and "x" (+ (in "A-F" "a-f" "0-9")))))
                         ;; Fira code:
                         "Fl"  "Tl"  "fi"  "fj"  "fl"  "ft"
                         ;; The few not covered by the regexps.
                         "{|"  "[|"  "]#"  "(*"  "}#"  "$>"  "^="))
 ;; Enables ligature checks globally in all buffers. You can also do it
 ;; per mode with `ligature-mode'.
 (global-ligature-mode t))

(straight-use-package 'nerd-icons)

(use-package nerd-icons
 :custom
 ;; The Nerd Font you want to use in GUI
 ;; "Symbols Nerd Font Mono" is the default and is recommended
 ;; but you can use any other Nerd Font if you want
 (nerd-icons-font-family "Symbols Nerd Font Mono")

 )

(straight-use-package 'org)

(require 'org)

(global-set-key (kbd "C-c l") #'org-store-link)
(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)

(straight-use-package 'org-roam)

(use-package org-roam
 :straight t
 :init
 (setq org-roam-directory (file-truename "~/org-roam"))
 :custom
 (org-roam-completion-everywhere t)
 :config
 (org-roam-db-autosync-mode))

(straight-use-package 'org-journal)

(use-package org-journal
 :straight t
 :custom
 (org-journal-dir "~/org/journal/")
 (org-journal-date-format "%A, %d %B %Y"))


(straight-use-package 'dashboard)
(require 'dashboard)
(dashboard-setup-startup-hook)

;; Set the title
(setq dashboard-banner-logo-title "Welcome to Emacs Dashboard")
;; Set the banner
(setq dashboard-startup-banner 'logo)
;; Value can be:
;;  - 'official which displays the official emacs logo.
;;  - 'logo which displays an alternative emacs logo.
;;  - an integer which displays one of the text banners
;;    (see dashboard-banners-directory files).
;;  - a string that specifies a path for a custom banner
;;    currently supported types are gif/image/text/xbm.
;;  - a cons of 2 strings which specifies the path of an image to use
;;    and other path of a text file to use if image isn't supported.
;;    (cons "path/to/image/file/image.png" "path/to/text/file/text.txt").
;;  - a list that can display an random banner,
;;    supported values are: string (filepath), 'official, 'logo and integers.

;; Content is not centered by default. To center, set
(setq dashboard-center-content t)
;; vertically center content
(setq dashboard-vertically-center-content t)

;; To disable shortcut "jump" indicators for each section, set
;; (setq dashboard-show-shortcuts nil)

(setq dashboard-items '((recents   . 5)
                       (bookmarks . 5)
                       (projects  . 5)
                       (agenda    . 5)
                       (registers . 5)))

(setq dashboard-display-icons-p t)     ; display icons on both GUI and terminal
(setq dashboard-icon-type 'nerd-icons) ; use `nerd-icons' package

(setq dashboard-set-heading-icons t)
(setq dashboard-set-file-icons t)

(setq initial-buffer-choice (lambda () (get-buffer-create dashboard-buffer-name)))

(setq dashboard-projects-switch-function 'counsel-projectile-switch-project-by-name)


(straight-use-package 'magit)

(use-package magit
 :straight t
 :commands
 (magit-status magit-get-current-branch))

(setq magit-git-executable "/opt/homebrew/bin/git") ;; or wherever your Git is

(straight-use-package 'forge)

(use-package forge
 :after magit)

(straight-use-package 'gptel)
(use-package gptel
 :straight t)

(require 'gptel)
(setq gptel-model 'claude-3.7-sonnet
     gptel-backend (gptel-make-gh-copilot "Copilot"))

(straight-use-package
'(copilot :type git :host github :repo "copilot-emacs/copilot.el" :files ("*.el")))

(use-package copilot
 :straight t
 :hook (prog-mode . copilot-mode)
 :config
 (define-key copilot-mode-map (kbd "C-<tab>") #'copilot-accept-completion))

(straight-use-package 'python)

(straight-use-package 'lsp-mode)

(use-package lsp-mode
 :straight t
 :hook ((python-mode . lsp))
 :commands lsp
 :custom
 (lsp-pylsp-plugins-flake8-enabled t)
 (lsp-pylsp-plugins-black-enabled t)
 (lsp-pylsp-plugins-pylint-enabled nil))

(straight-use-package 'blacken)

(use-package blacken
 :straight t
 :hook (python-mode . blacken-mode))

(straight-use-package 'reformatter)
(require 'reformatter)

(reformatter-define shfmt
 :program "shfmt"
 :args '("-i" "2" "-ci"))

(straight-use-package 'dockerfile-mode)

(add-to-list 'auto-mode-alist '("Dockerfile\\'" . dockerfile-mode))


(straight-use-package 'vterm)

(require 'vterm)

(straight-use-package 'yasnippet)

(add-to-list 'load-path
             "~/.emacs.d/plugins/yasnippet")
(require 'yasnippet)
(yas-global-mode 1)

(straight-use-package 'yasnippet-snippets)

(electric-pair-mode +1)

(straight-use-package 'rainbow-delimiters)

(straight-use-package 'parinfer-rust-mode)
(use-package parinfer-rust-mode
 :hook ((prog-mode . parinfer-rust-mode)))

(straight-use-package 'flycheck-clj-kondo)

(straight-use-package 'cider)

;; Add to your init file to ensure proper loading order
(with-eval-after-load 'cider
  (require 'cider-mode)
  (require 'cider-docstring)
  (require 'cider-xref))

(use-package clojure-mode
 :ensure t
 :config
 (require 'flycheck-clj-kondo))


;; .emacs ends here
