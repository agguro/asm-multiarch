ROOT := ../../..
PROGRAM ?= $(LONG)
VARIANT := $(PROGRAM)
SOURCES := main.s decimal.s write_span.s
INCLUDES += ../timed.inc ../timed.mk $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
ifeq ($(PROGRAM),$(SHORT))
OPTIONS := --defsym short_name=1
else ifneq ($(PROGRAM),$(LONG))
$(error select $(LONG) or $(SHORT))
endif
vpath %.s $(ROOT)/lib/math $(ROOT)/lib/io
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all variants callgrind
test smoke: check
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
test-all variants:
	@set -e; for p in $(LONG) $(SHORT); do \
	    $(MAKE) BUILD_MODE=release PROGRAM=$$p test; \
	    $(MAKE) BUILD_MODE=debug PROGRAM=$$p test; \
	done
callgrind: check
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(OUT)/callgrind.out $(BIN) $(PROFILE_ARGS)
