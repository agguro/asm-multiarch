VARIANT ?= subtree
CONFIGS := subtree archive historical
LOGO := yes
ifeq ($(VARIANT),subtree)
PROGRAM := appiconmemory
EXTRA_LIBS := libglib-2.0.so.0
OPTIONS := --defsym ARCHIVE=0
else ifneq ($(filter archive historical,$(VARIANT)),)
PROGRAM := appiconmem
OPTIONS := --defsym ARCHIVE=1
else
$(error select subtree, archive or historical)
endif
include ../../../common/gtk_window.mk
.PHONY: historical
historical:
	$(MAKE) VARIANT=historical BUILD_MODE=debug gui-test
object: image
.PHONY: image
image: $(OUT)/main.o
	$(CROSS)objcopy --dump-section .rodata=$(OUT)/data.bin $< $(OUT)/copy.o
	cmp -n $$(wc -c <$(PICTURES)/logo.png) $(PICTURES)/logo.png $(OUT)/data.bin
