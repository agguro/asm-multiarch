ROOT := ../../..
PROGRAM := dealcards
VARIANT ?= subtree
TICKS ?= live
ifeq ($(TICKS),fixed)
TICK_FLAGS := --defsym TEST_TICK=73
else ifneq ($(TICKS),live)
$(error TICKS must be live or fixed)
endif
CONFIG := $(VARIANT)/$(TICKS)
SOURCES := main.s $(ROOT)/lib/io/write_span.s
ifeq ($(VARIANT),subtree)
SOURCES += $(ROOT)/lib/io/print_stringz.s $(ROOT)/lib/strings/strlen.s \
           $(ROOT)/lib/io/print_uint8array.s $(ROOT)/lib/conversion/u64toa.s \
           $(addprefix $(ROOT)/lib/math/,fisher_yates_shuffle.s sattolo_shuffle.s merge_shuffle.s)
else ifneq ($(VARIANT),archive)
$(error VARIANT must be subtree or archive)
endif
include $(ROOT)/common/pie.mk
AS_OPTIONS += --defsym ARCHIVE=$(if $(filter archive,$(VARIANT)),1,0) $(TICK_FLAGS)

.PHONY: variants
variants:
	+$(MAKE) VARIANT=subtree TICKS=fixed test-all
	+$(MAKE) VARIANT=archive TICKS=fixed test-all
	+$(MAKE) VARIANT=archive TICKS=live test-all
	+$(MAKE) VARIANT=subtree TICKS=live test-all
test smoke: check
	timeout 6 python3 -E test.py $(BIN) $(VARIANT) $(TICKS)
