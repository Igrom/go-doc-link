;;; go-doc-link.el --- Store Org links from Go LSP documentation -*- lexical-binding: t -*-

;; Author: Igor Eugeniusz Sowinski <igor@sowinski.blue>
;; Package-Version: 0.1.0
;; Package-Requires: ((emacs "29.1") (lsp-mode "8.0"))
;; Keywords: go, lsp, org, docs

;;; Commentary:
;;
;; Provides two functions:
;;
;; `go-doc-link--markdown-links' extracts all HTTP/HTTPS links from a
;; Markdown string, returning a list of (description . url) cons cells.
;;
;; `go-doc-link-store' queries the LSP server for hover documentation at
;; point, extracts links from the Markdown response, lets you pick one
;; via `completing-read', and registers it as an Org link via
;; `org-store-link-plist'.

;;; Code:

(require 'lsp-mode)
(require 'org)

;;; Link extraction

(defun go-doc-link--markdown-links (text)
  "Return all HTTP/HTTPS links found in the Markdown string TEXT.
Each link is a cons cell (DESCRIPTION . URL).
Handles inline links [desc](url) and bare/angle-bracket URLs.
Inline links take priority: bare-URL scanning skips text already
consumed by an inline-link match."
  (let ((links '())
        ;; Ranges (beg . end) of inline links already captured, so the
        ;; bare-URL pass does not produce duplicates for the URL part.
        (inline-ranges '()))
    (with-temp-buffer
      (insert text)
      ;; --- Pass 1: inline Markdown links [description](url) ---
      (goto-char (point-min))
      (while (re-search-forward
              (rx "[" (group (+ (not (any "]")))) "]"
                  "(" (group (seq (or "http" "https") "://" (+ (not (any ")"))))) ")")
              nil t)
        (let ((desc (match-string-no-properties 1))
              (url  (match-string-no-properties 2))
              (beg  (match-beginning 0))
              (end  (match-end 0)))
          (push (cons desc url) links)
          (push (cons beg end) inline-ranges)))
      ;; --- Pass 2: bare and angle-bracket URLs ---
      (goto-char (point-min))
      (while (re-search-forward
              (rx (or "<" word-boundary)
                  (group (seq (or "http" "https") "://"
                              (+ (not (any " \t\n\r<>)\"")))))
                  (? ">"))
              nil t)
        (let ((url (match-string-no-properties 1))
              (pos (match-beginning 1)))
          ;; Skip if this position falls inside an already-captured inline link.
          (unless (cl-some (lambda (range)
                             (and (>= pos (car range)) (< pos (cdr range))))
                           inline-ranges)
            (push (cons url url) links)))))
    (nreverse links)))

;;; Org link storage

(defun go-doc-link-store ()
  "Store an Org link from the Go LSP documentation at point.

Queries the LSP server for hover information, parses all HTTP/HTTPS
links from the Markdown response, prompts for a choice with
`completing-read', and registers the selection via
`org-store-link-plist'."
  (interactive)
  (when (derived-mode-p 'go-mode)
    (let* ((response  (lsp--send-request
                       (lsp--make-request "textDocument/hover"
                                          (lsp--text-document-position-params))))
           (contents  (and response (lsp:hover-contents response)))
           (_ (unless contents (user-error "No hover documentation at point")))
           (_ (unless (lsp-markup-content? contents)
                (user-error "Hover response is not MarkupContent")))
           (markdown  (lsp:markup-content-value contents))
           (links     (go-doc-link--markdown-links markdown))
           (_ (unless links (user-error "No links found in documentation")))
           ;; Build an alist: display-string -> (desc . url)
           (candidates (mapcar (lambda (link)
                                 (cons (format "%s <%s>" (car link) (cdr link))
                                       link))
                               links))
           (choice     (completing-read "Store doc link: " candidates nil t))
           (link       (cdr (assoc choice candidates)))
           (url        (cdr link))
           (desc       (car link)))
      (setq org-store-link-plist (list :link url :description desc))
      (push (list url desc) org-stored-links))))

(provide 'go-doc-link)
;;; go-doc-link.el ends here
