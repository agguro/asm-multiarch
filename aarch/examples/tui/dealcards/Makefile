ROOT := ../../..
PROGRAM := dealcards
VARIANT ?= subtree
TICKS ?= live
CHOICE := $(VARIANT)
override VARIANT := $(CHOICE)/$(TICKS)
SOURCES := main.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/math $(ROOT)/lib/strings $(ROOT)/lib/conversion
ifeq ($(CHOICE),subtree)
SOURCES += print_stringz.s strlen.s print_uint8array.s u64toa.s \
           fisher_yates_shuffle.s sattolo_shuffle.s merge_shuffle.s
DEFINES := --defsym ARCHIVE=0
else ifeq ($(CHOICE),archive)
DEFINES := --defsym ARCHIVE=1
else
$(error select subtree or archive)
endif
ifeq ($(TICKS),fixed)
DEFINES += --defsym TEST_TICK=73
else ifneq ($(TICKS),live)
$(error select live or fixed)
endif
include $(ROOT)/common/program.mk
RUN_BIN := $(BIN)$(if $(filter release,$(BUILD_MODE)),.stripped)
all: $(RUN_BIN)
$(BIN).stripped: $(BIN)
	$(CROSS)strip -o $@ $<
.PHONY: test smoke test-all variants
test smoke: check $(RUN_BIN)
	python3 -BE test.py $(RUN_BIN) $(CHOICE) $(TICKS) $(QEMU) $(SYSROOT)
test-all variants:
	@set -e; for v in subtree archive; do for tick in fixed live; do \
	  for mode in release debug; do \
	    $(MAKE) VARIANT=$$v TICKS=$$tick BUILD_MODE=$$mode test; \
	  done; done; done
