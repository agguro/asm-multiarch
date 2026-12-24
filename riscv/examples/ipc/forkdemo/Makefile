PROGRAM := forkdemo
ARGS := -f
include ../fork.mk
.PHONY: full
full: check
	timeout 45 python3 -E test.py $(BIN) $(QEMU) $(SYSROOT) full
