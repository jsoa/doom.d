;;; modules/+lsp.el -*- lexical-binding: t; -*-

;; `lsp-pyright-multi-root' defaults to t, which folds every project
;; ever visited in the session into ONE shared pyright server --
;; genesis, greyhound, and whatever else happens to still be open,
;; each getting its own "service instance" but all sharing one
;; process's startup queue and one pythonPath (genesis's own venv
;; leaks into every other project's config response, confirmed via
;; `lsp-log-io'). With enough projects open at once -- two of them
;; tens of thousands of files -- a freshly-opened file can get
;; analysed before its own project's config has finished loading and
;; fall through to a bogus, sourceless "<default>" environment
;; instead, which is exactly what produced spurious
;; `reportMissingImports' on a real, correctly-configured import.
;; Disabling this gives each project its own independent pyright
;; process again.
;;
;; This must be a top-level `setq', NOT set inside `after! lsp-mode':
;; lsp-pyright's client is registered with `:multi-root
;; lsp-pyright-multi-root', which bakes in whatever the variable's
;; value is at the moment lsp-pyright.el itself loads. Doom's own
;; `:lang python +lsp' module also hooks off `lsp-mode' loading to
;; require lsp-pyright, and if that callback runs before an `after!
;; lsp-mode' block here, the client gets registered with the t
;; default before this file's setq ever fires -- and once registered,
;; re-setting the variable does nothing, since nothing re-registers
;; the client. A plain top-level setq here runs while doom.d's own
;; config.el loads, well before any Python file is opened and
;; lsp-pyright.el ever gets required, so it always wins the race.
(setq lsp-pyright-multi-root nil)

(after! lsp-mode
  (setq lsp-completion-provider :capf
        lsp-enable-snippet t
        lsp-enable-symbol-highlighting t

        ;; Performance
        lsp-headerline-breadcrumb-enable nil
        read-process-output-max (* 1024 1024)
        lsp-idle-delay 0.5
        lsp-log-io nil

        ;; Python
        lsp-pyright-python-executable-cmd "python"
        lsp-pyright-disable-tagged-hints t

        ;; Angular
        lsp-angular-language-server-command
        '("ngserver" "--stdio"
          "--tsProbeLocations" "."
          "--ngProbeLocations" "."))

  (add-to-list
   'lsp-language-id-configuration
   '(html-ts-mode . "html")))

(after! lsp-ui
  ;; Expose is the hover/documentation UI now.
  ;; Keep LSP diagnostics available, but disable competing visual popups/text.
  (setq lsp-ui-doc-enable nil
        lsp-ui-doc-show-with-cursor nil
        lsp-ui-doc-show-with-mouse nil

        ;; Every specific sideline feature is disabled below, so there's
        ;; nothing left for the sideline itself to show -- keep it off
        ;; too, rather than leaving it enabled with nothing to display.
        lsp-ui-sideline-enable nil
        lsp-ui-sideline-show-hover nil
        lsp-ui-sideline-show-diagnostics nil
        lsp-ui-sideline-show-code-actions nil))
