EMACS ?= emacs
PACKAGE = go-doc-link
ELPA = $(HOME)/.emacs.d/elpa
DEPS = lsp-mode-20260408.702 dash-20260221.1346 f-20241003.1131 \
       s-20220902.1511 ht-20230703.558 spinner-1.7.4 \
       markdown-mode-20260321.143 lv-20200507.1518 \
       buttercup-20260501.2028

LOAD_PATH = $(foreach d,$(DEPS),--eval "(add-to-list 'load-path \"$(ELPA)/$(d)\")")

.PHONY: test compile clean

## Run the Buttercup test suite
test:
	$(EMACS) -Q --batch \
	  $(LOAD_PATH) \
	  --eval "(add-to-list 'load-path default-directory)" \
	  -l buttercup \
	  -f buttercup-run-discover

## Byte-compile the main file; any warnings are treated as errors
compile:
	$(EMACS) -Q --batch \
	  --eval "(setq byte-compile-error-on-warn t)" \
	  -f batch-byte-compile $(PACKAGE).el

clean:
	rm -f *.elc
