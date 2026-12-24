ROOT := ../../..
PROGRAM := biorhythm
SOURCES := main.s daysinmonth.s leapyear.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/time $(ROOT)/lib/io
include $(ROOT)/common/program.mk
RUN_BIN := $(BIN)$(if $(filter release,$(BUILD_MODE)),.stripped)
all: $(RUN_BIN)
$(BIN).stripped: $(BIN)
	$(CROSS)strip -o $@ $<
.PHONY: test smoke test-all
test smoke: check $(RUN_BIN)
	python3 -BE test.py $(RUN_BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
