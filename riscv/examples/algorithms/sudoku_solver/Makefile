ROOT := ../../..
PROGRAM := sudoku_solver
SOURCES := main.s sudoku.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s $(ROOT)/lib/algorithms $(ROOT)/lib/io
include $(ROOT)/common/program.mk
.PHONY: test smoke test-all

smoke: check
	$(RUN) $(BIN)
test: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
