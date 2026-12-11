;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;;; =============================================================================
;;; Identification & Environment
;;; =============================================================================

(setq org-directory "~/org/")

;;; =============================================================================
;;; UI & Appearance
;;; =============================================================================

(setq doom-theme 'doom-gruvbox)

(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 18 :weight 'regular)
      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 18))

(setq display-line-numbers-type 'relative)

;; Cursor configuration: static box cursor across all states
(setq-default cursor-type 'box)
(blink-cursor-mode -1)

(after! evil
  (setq evil-normal-state-cursor '(box)
        evil-insert-state-cursor '(box)
        evil-visual-state-cursor '(box)
        evil-replace-state-cursor '(box)
        evil-operator-state-cursor '(box)
        evil-motion-state-cursor '(box)
        evil-emacs-state-cursor '(box))
  (evil-define-key '(normal visual motion) 'global
    "gj" #'evil-next-visual-line
    "gk" #'evil-previous-visual-line))

;;; =============================================================================
;;; Dashboard / Splash Screen
;;; =============================================================================

(setq fancy-splash-image (expand-file-name "splash.png" doom-user-dir))

;; Ensure dashboard uses fancy image banner
(setq +dashboard-ascii-banner-fn #'+dashboard-draw-ascii-banner-fn)

;; Clean dashboard appearance: hide menus, load benchmark, and footer
;;(remove-hook '+dashboard-functions #'+dashboard-widget-shortmenu)
(remove-hook '+dashboard-functions #'+dashboard-widget-loaded)
(remove-hook '+dashboard-functions #'+dashboard-widget-footer)

;;; =============================================================================
;;; Performance Optimizations
;;; =============================================================================

;; Garbage collection tuning (defer GC during active use to eliminate stutter)
(use-package! gcmh
  :init
  (setq gcmh-idle-delay 'auto
        gcmh-auto-idle-delay-factor 10
        gcmh-high-cons-threshold (* 128 1024 1024))
  :config
  (gcmh-mode 1))

;; Faster IPC/process communication (LSP, Eglot, Vterm)
(setq read-process-output-max (* 3 1024 1024))

;; Display & scrolling optimizations
(setq fast-but-imprecise-scrolling t
      jit-lock-defer-time 0
      inhibit-compacting-font-caches t)

;; Disable bidirectional text rendering overhead
(setq-default bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

;;; =============================================================================
;;; Packages & Modules
;;; =============================================================================

;; Eglot performance tuning (prevent memory bloat & UI freezes)
(after! eglot
  (setq eglot-events-buffer-size 0
        eglot-connect-timeout 10
        eglot-sync-connect nil))

;; Mason package manager integration
(use-package! mason
  :config (mason-setup))

;;; =============================================================================
;;; Org Mode
;;; =============================================================================

(after! org
  ;; Make 'o' and 'O' continue lists and numbered items in Evil normal mode
  (setq evil-org-special-o/O '(table-row item))

  ;; Auto-continue list items (numbered 1., 2., 3., bullet points, and checkboxes) on RET.
  ;; Pressing RET on an empty list item cleans up the item bullet and ends the list.
  (defun +org/return-or-auto-item ()
    "Continue list items and table rows on RET, or terminate list if item is empty."
    (interactive)
    (cond
     ;; In tables, move to the next row
     ((org-at-table-p)
      (org-table-justify-field-maybe)
      (call-interactively #'org-table-next-row))
     ;; On an empty list item (e.g. '1. ' or '- '), pressing RET deletes the bullet and finishes the list
     ((and (org-at-item-p)
           (string-match-p "^\\s-*\\(?:[0-9]+[.)]\\|[-+*]\\)\\s-*$"
                           (buffer-substring-no-properties
                            (line-beginning-position)
                            (line-end-position))))
      (delete-region (line-beginning-position) (line-end-position)))
     ;; On an existing list item, insert the next numbered/bulleted item
     ((org-at-item-p)
      (org-insert-item (org-at-item-checkbox-p)))
     ;; Default Org return behavior
     (t
      (org-return electric-indent-mode))))

  (map! :map evil-org-mode-map
        :i [return] #'+org/return-or-auto-item
        :i "RET"    #'+org/return-or-auto-item))


(after! mu4e
  (setq mu4e-get-mail-command "mbsync -a"
        mu4e-update-interval 300 ; sync every 5 minutes (optional)
        smtpmail-smtp-server "imap.gmail.com"
        smtpmail-smtp-service 465
        smtpmail-stream-type 'ssl)

  (set-email-account! "Personal"
    '((mu4e-sent-folder       . "/Personal/Sent")
      (mu4e-drafts-folder     . "/Personal/Drafts")
      (mu4e-trash-folder      . "/Personal/Trash")
      (mu4e-refile-folder     . "/Personal/Archive")
      (smtpmail-smtp-user     . "rc2refcell@example.com")
      (user-mail-address      . "rc2refcell@example.com")
      (user-full-name         . "Reference Cell")
      (mu4e-compose-signature . "---\nrefcell"))
    t)) ; 't' sets this as the default account
