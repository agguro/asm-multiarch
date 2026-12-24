VARIANT ?= subtree
CONFIGS := subtree archive historical
LOGO := yes
ifeq ($(VARIANT),subtree)
PROGRAM := aboutbox
ASSETS = $(PICTURES)/picture.png
OPTIONS := --defsym ARCHIVE=0
else ifneq ($(filter archive historical,$(VARIANT)),)
PROGRAM := aboutbox-archive
ASSETS := review-picture.png
OPTIONS := --defsym ARCHIVE=1
else
$(error select subtree, archive or historical)
endif
include ../../../common/gtk_window.mk
.PHONY: historical
historical:
	$(MAKE) VARIANT=historical BUILD_MODE=debug gui-test
.PHONY: images
images: $(OUT)/main.o
	$(CROSS)objcopy --dump-section .rodata=$(OUT)/data.bin $< $(OUT)/copy.o
	cat $(PICTURES)/logo.png $(ASSETS) | cmp -n $$(cat $(PICTURES)/logo.png $(ASSETS) | wc -c) - $(OUT)/data.bin
object: images
