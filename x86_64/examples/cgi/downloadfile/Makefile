PROGRAM := downloadfile
CLIENT := downloadfile.html
INCLUDES = $(ROOT)/include/linux/file.inc
CONFIG ?= archive
ifeq ($(CONFIG),archive)
ASSET := logo.png
LOCATION := logo.png
else ifeq ($(CONFIG),review)
ASSET := ../../gui/gtk3/resources/pictures/logo.png
LOCATION := logo.png
else ifeq ($(CONFIG),subtree)
ASSET := logo.png
LOCATION := downloads/logo.png
else
$(error CONFIG must be archive, review or subtree)
endif
include ../common.mk
ifeq ($(CONFIG),subtree)
AS_OPTIONS += --defsym subdirectory=1
endif
.PHONY: variants stage-logo
stage-logo: $(ASSET)
	install -Dm644 $< $(DIR)/site/bin/$(LOCATION)
install: stage-logo
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=archive install
	+$(MAKE) CONFIG=review test-all
	+$(MAKE) CONFIG=review install
	+$(MAKE) CONFIG=subtree test-all
	+$(MAKE) CONFIG=subtree install
