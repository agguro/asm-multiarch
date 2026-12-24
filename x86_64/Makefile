# The maintained destinations are listed explicitly in tools/tests.tsv.
# Avoid recursive discovery of historical Makefiles under examples/.
JOBS ?= 4
BUILD_MODE ?= release
VALIDATE = python3 -BE tools/validate.py --jobs $(JOBS)
.DEFAULT_GOAL := all
.NOTPARALLEL:
.PHONY: all release debug check test rebuild clean audit
all:
	$(VALIDATE) all --mode $(BUILD_MODE)
release debug:
	$(VALIDATE) all --mode $@
check: audit
	$(VALIDATE) check --mode $(BUILD_MODE)
test rebuild clean:
	$(VALIDATE) $@
audit:
	python3 -BE tools/recipes.py | cmp - recipes.tsv
	python3 -BE tools/progress.py
	python3 -BE tools/audit.py
