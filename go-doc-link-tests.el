;;; go-doc-link-tests.el --- Tests for go-doc-link -*- lexical-binding: t -*-
(require 'buttercup)
(require 'go-doc-link)

(describe "go-doc-link--markdown-links"

  (it "returns nil for an empty string"
    (expect (go-doc-link--markdown-links "") :to-be nil))

  (it "returns nil for plain text with no links"
    (expect (go-doc-link--markdown-links "No links here, just text.") :to-be nil))

  (it "parses a single inline link"
    (expect (go-doc-link--markdown-links "[fmt](https://pkg.go.dev/fmt)")
            :to-equal '(("fmt" . "https://pkg.go.dev/fmt"))))

  (it "parses multiple inline links"
    (expect (go-doc-link--markdown-links
             "[fmt](https://pkg.go.dev/fmt) and [os](https://pkg.go.dev/os)")
            :to-equal '(("fmt" . "https://pkg.go.dev/fmt")
                        ("os"  . "https://pkg.go.dev/os"))))

  (it "parses a bare HTTPS URL"
    (expect (go-doc-link--markdown-links "See https://pkg.go.dev/fmt for details.")
            :to-equal '(("https://pkg.go.dev/fmt" . "https://pkg.go.dev/fmt"))))

  (it "parses a bare HTTP URL"
    (expect (go-doc-link--markdown-links "See http://example.com for details.")
            :to-equal '(("http://example.com" . "http://example.com"))))

  (it "parses an angle-bracket URL"
    (expect (go-doc-link--markdown-links "See <https://pkg.go.dev/fmt>.")
            :to-equal '(("https://pkg.go.dev/fmt" . "https://pkg.go.dev/fmt"))))

  (it "does not duplicate the URL when an inline link contains an HTTPS URL"
    ;; The bare-URL pass must not re-capture the URL inside [desc](url).
    (let ((result (go-doc-link--markdown-links "[fmt](https://pkg.go.dev/fmt)")))
      (expect (length result) :to-be 1)
      (expect (car result) :to-equal '("fmt" . "https://pkg.go.dev/fmt"))))

  (it "handles a mix of inline links and bare URLs"
    (let ((result (go-doc-link--markdown-links
                   "[fmt](https://pkg.go.dev/fmt)\nhttps://go.dev")))
      (expect result :to-equal '(("fmt"        . "https://pkg.go.dev/fmt")
                                 ("https://go.dev" . "https://go.dev")))))

  (it "excludes non-HTTP schemes from inline links"
    (expect (go-doc-link--markdown-links "[repo](ftp://example.com/repo)")
            :to-be nil))

  (it "excludes non-HTTP schemes from bare URLs"
    (expect (go-doc-link--markdown-links "ftp://example.com/repo")
            :to-be nil))

  (it "handles a realistic Go LSP hover snippet"
    (let* ((text (concat "```go\nfunc fmt.Println(a ...any) (n int, err error)\n```\n\n"
                         "Println formats using the default formats for its operands.\n"
                         "See [fmt](https://pkg.go.dev/fmt#Println) and "
                         "<https://pkg.go.dev/fmt> for the full documentation."))
           (result (go-doc-link--markdown-links text)))
      (expect (length result) :to-be 2)
      (expect (nth 0 result) :to-equal '("fmt" . "https://pkg.go.dev/fmt#Println"))
      (expect (nth 1 result) :to-equal '("https://pkg.go.dev/fmt" . "https://pkg.go.dev/fmt")))))

;;; go-doc-link-tests.el ends here
