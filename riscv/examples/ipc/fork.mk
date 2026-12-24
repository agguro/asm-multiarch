ROOT := ../../..
CONFIG ?= default
CONFIGS ?= $(CONFIG)
VARIANT := $(CONFIG)
WAIT ?= wait_child.s
SOURCES := main.s $(WAIT) write_span.s $(EXTRA)
INCLUDES += ../fork.mk $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
vpath %.s $(ROOT)/lib/ipc $(ROOT)/lib/io
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all variants callgrind
test smoke: check
	timeout 20 python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
test-all variants:
	@set -e; for config in $(CONFIGS); do \
	    $(MAKE) CONFIG=$$config BUILD_MODE=release test; \
	    $(MAKE) CONFIG=$$config BUILD_MODE=debug test; \
	done
ifndef PRIVATE_PROFILE
callgrind: check
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(OUT)/callgrind.out.%p $(BIN) $(ARGS) </dev/null >/dev/null
endif
