PROGRAM := downloadfile
CLIENT := downloadfile.html
INCLUDES = $(ROOT)/include/linux/file.inc
CONFIG ?= archive
ifeq ($(CONFIG),archive)
ASSET := logo.png
LOCATION := logo.png
else ifeq ($(CONFIG),review)
ASSET := review.png
LOCATION := logo.png
else ifeq ($(CONFIG),subtree)
ASSET := logo.png
LOCATION := downloads/logo.png
else
$(error CONFIG must be archive, review or subtree)
endif
MULTI_CONFIG := 1
override VARIANT := $(CONFIG)
include ../common.mk
ifeq ($(CONFIG),subtree)
DEFINES += --defsym SUBDIRECTORY=1
endif
.PHONY: variants stage-logo
stage-logo: $(ASSET)
	install -Dm644 $< $(OUT)/site/bin/$(LOCATION)
install: stage-logo
variants test-all:
	+$(MAKE) CONFIG=archive selected-tests
	+$(MAKE) CONFIG=review selected-tests
	+$(MAKE) CONFIG=subtree selected-tests
