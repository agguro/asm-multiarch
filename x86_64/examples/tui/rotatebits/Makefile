ROOT := ../../..
PROGRAM := rotatebits
VARIANT ?= subtree
ifneq ($(VARIANT),subtree)
ifneq ($(VARIANT),archive)
$(error VARIANT must be subtree or archive)
endif
endif
CONFIG := $(VARIANT)
SOURCES := main.s $(ROOT)/lib/io/write_span.s
ifeq ($(VARIANT),subtree)
SOURCES += $(ROOT)/lib/io/print_stringz.s $(ROOT)/lib/strings/strlen.s $(ROOT)/lib/conversion/u64tobin.s $(ROOT)/lib/math/signed_rotate.s
else
SOURCES += $(ROOT)/lib/math/josephus.s $(ROOT)/lib/math/nlz_bisect.s
endif
include $(ROOT)/common/pie.mk
AS_OPTIONS += --defsym ARCHIVE=$(if $(filter archive,$(VARIANT)),1,0)

.PHONY: variants
variants:
	+$(MAKE) VARIANT=subtree test-all
	+$(MAKE) VARIANT=archive test-all
	+$(MAKE) VARIANT=subtree test
test smoke: check
	timeout 6 python3 -E test.py $(BIN) $(VARIANT)
