ROOT := ../../..
CONFIG ?= archive
SOURCES := main.s $(ROOT)/lib/io/write_span.s
INCLUDES := $(ROOT)/include/validation/mod97.inc
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
ifeq ($(CONFIG),basics)
AS_OPTIONS += --defsym basics=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
$(OBJECTS): ../mod97.mk
$(DIR)/libmodulo97.a: $(ROOT)/lib/modulo97/libmodulo97.s ../mod97.mk Makefile
	@mkdir -p $(@D)
	$(AS) $(filter-out -al=%,$(AS_OPTIONS)) -o $(@D)/modulo97.o $<
	$(AR) rcs $@ $(@D)/modulo97.o
$(BIN): $(DIR)/libmodulo97.a
test smoke: check
	timeout 12 python3 -B -E ../mod97_test.py $(BIN) $(WIDTH) $(RULE) $(COMMAND)
.PHONY: variants callgrind
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=basics test-all
callgrind: check
	timeout 12 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN)
