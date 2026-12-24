ROOT := ../../..
SOURCES := main.s write_span.s $(SUPPORT)
INCLUDES += ../common.mk $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/cgi
include $(ROOT)/common/program.mk
DEFINES += -al=$(@:.o=.lst)
.PHONY: again pristine install test smoke test-all callgrind
again:
	$(MAKE) -B all
pristine: clean
install: check
	install -Dm755 $(BIN) $(OUT)/site/bin/$(PROGRAM)
	install -Dm644 $(CLIENT) $(OUT)/site/html/$(notdir $(CLIENT))
test smoke: check
	timeout 20 python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
ifndef MULTI_CONFIG
test-all: selected-tests
endif
.PHONY: selected-tests
selected-tests:
	$(MAKE) BUILD_MODE=release test install
	$(MAKE) BUILD_MODE=debug test install
callgrind: check
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires a native RISC-V 64 host'; exit 1; }
	timeout 10 env -i $(PROFILE_ENV) valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(OUT)/callgrind.out $(BIN) </dev/null >/dev/null
