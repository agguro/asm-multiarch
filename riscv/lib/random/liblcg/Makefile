LIBRARY := liblcg
CONFIG ?= imul
HEADERS := ../seed.inc
ifeq ($(CONFIG),mul)
OPTIONS := --defsym full_product=1
else ifneq ($(CONFIG),imul)
$(error CONFIG must be imul or mul)
endif
include ../provider.mk
.PHONY: variants full-product
variants: test-all
ifeq ($(CONFIG),imul)
test-all: full-product
full-product:
	$(MAKE) CONFIG=mul test-all
endif
