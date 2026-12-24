ROOT := ../../../..
PROGRAM := sleep
SOURCES := main.s sleep.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst)
vpath sleep.s $(ROOT)/lib/system
vpath write_span.s $(ROOT)/lib/io
include $(ROOT)/common/program.mk
RUN_BIN := $(BIN)$(if $(filter release,$(BUILD_MODE)),.stripped)
all: $(RUN_BIN)
$(BIN).stripped: $(BIN)
	$(CROSS)strip -o $@ $<
.PHONY: test smoke test-all profile
test smoke: check $(RUN_BIN)
	python3 -BE test.py $(RUN_BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
profile: debug
	timeout 12 $(QEMU) -L $(SYSROOT) -d in_asm,exec -D build/debug/trace.log build/debug/$(VARIANT)/sleep
	grep -q 'IN: sleep' build/debug/trace.log
