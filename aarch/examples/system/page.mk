ROOT := ../../..
PROGRAM := $(notdir $(CURDIR))
SOURCES := main.s
INCLUDES := ../page.inc ../page.mk $(ROOT)/include/linux.inc
LAYOUT ?= default
DENY ?= 0
VARIANT := $(LAYOUT)-$(DENY)
DEFINES = -I .. $(if $(filter 1,$(DENY)),--defsym DENY=1) $(if $(filter literal,$(LAYOUT)),--defsym LITERAL=1)
include $(ROOT)/common/program.mk
.PHONY: test test-all
test: check
	@status=0; $(RUN) $(BIN) >$(OUT)/actual || status=$$?; test $$status = $(DENY)
	cmp $(OUT)/actual $(if $(filter 1,$(DENY)),failed.txt,expected.txt)
test-all:
	+@set -e; for layout in $(LAYOUTS); do for mode in release debug; do for deny in 0 1; do \
	    $(MAKE) LAYOUT=$$layout BUILD_MODE=$$mode DENY=$$deny test; \
	done; done; done
