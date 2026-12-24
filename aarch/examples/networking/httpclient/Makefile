PROGRAM := httpclient
HEADERS = $(ROOT)/include/networking/stream_client.inc
.DEFAULT_GOAL := all
CONFIG ?= verbose
VARIANT := $(CONFIG)
ifeq ($(CONFIG),quiet)
OPTIONS := --defsym quiet=1
else ifneq ($(CONFIG),verbose)
$(error CONFIG must be verbose or quiet)
endif
.PHONY: variants
variants:
	$(MAKE) test-all
TEST_CONFIGS := verbose quiet
include ../client.mk
