PROGRAM := httpserver
CONFIG ?= archive
VARIANT := $(CONFIG)
ifeq ($(CONFIG),basics)
OPTIONS := --defsym basics=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
TESTER := test.py
TEST_CONFIGS := archive basics
include ../client.mk
vpath wait_child.s $(ROOT)/lib/ipc
$(BIN): $(OUT)/wait_child.o
.PHONY: variants
variants: test-all
