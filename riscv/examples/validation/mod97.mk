ROOT := ../../..
CONFIG ?= archive
VARIANT := $(CONFIG)
SOURCES := main.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc $(ROOT)/include/validation/mod97.inc ../mod97.mk
DEFINES = -al=$(@:.o=.lst)
vpath write_span.s $(ROOT)/lib/io
vpath libmodulo97.s $(ROOT)/lib/modulo97
ifeq ($(CONFIG),basics)
DEFINES += --defsym basics=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
include $(ROOT)/common/program.mk
$(OUT)/libmodulo97.a: $(OUT)/libmodulo97.o
	$(CROSS)ar rcs $@ $<
$(BIN): $(OUT)/libmodulo97.a
.PHONY: test smoke test-all variants archive-release archive-debug basics-release basics-debug
test smoke: check
	python3 -BE ../mod97_test.py $(BIN) $(WIDTH) $(RULE) $(COMMAND) $(QEMU) $(SYSROOT)
test-all variants: archive-release archive-debug basics-release basics-debug
archive-release archive-debug basics-release basics-debug:
	$(MAKE) CONFIG=$(word 1,$(subst -, ,$@)) BUILD_MODE=$(word 2,$(subst -, ,$@)) test
