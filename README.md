# go-doc-link

Store Org links from Go LSP hover documentation directly into `org-stored-links`.

## Usage

With point on a Go symbol in a buffer managed by `lsp-mode`, call
`M-x go-doc-link-store`. The command queries the LSP server for hover
documentation, extracts all HTTP/HTTPS links from the Markdown response,
prompts you to choose one of them, and stores it via `org-store-link-plist` so
that `org-insert-link` (`C-c C-l`) can insert it afterwards.

## Installation

Install the package and associate "godoc" as a new link type:
    
```elisp
(use-package go-doc-link
  :ensure t
  :config
  (org-link-set-parameters "godoc" :store 'go-doc-link-store))
```

## Running tests

```sh
make test
```

## Byte-compiling

```sh
make compile
```

## Cleaning build artefacts

```sh
make clean
```
