PROGRAM := sigusr
EXTRA = $(ROOT)/lib/ipc/decimal_line.s
include ../signal.mk
.PHONY: callgrind
callgrind: check
	timeout 12 python3 -E test.py $(BIN) profile
