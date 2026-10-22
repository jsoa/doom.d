;;; modules/+compilation.el -*- lexical-binding: t; -*-

;;
;; Compilation
;;

(after! compile
  (setq compilation-scroll-output t
        ;; Jumping while output streams in would also fire on harmless
        ;; "file.py:182: DeprecationWarning" lines from a passing pytest run;
        ;; `jsoa/compilation-jump-on-failure' does it once the exit status is known.
        compilation-auto-jump-to-first-error nil
        compilation-error-screen-columns nil
        next-error-message-highlight t
        compilation-always-kill t
        compilation-skip-threshold 2
        )

  )

(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)

(defun jsoa/compilation-jump-on-failure (buffer message)
  "Jump to the first error in BUFFER only if the command failed."
  (when (string-match-p "exited abnormally" message)
    (with-current-buffer buffer
      (ignore-errors (first-error)))))

(add-hook 'compilation-finish-functions #'jsoa/compilation-jump-on-failure)
