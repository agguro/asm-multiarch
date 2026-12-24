PROGRAM := lockdemo
CONFIG ?= staging
CONFIGS := staging subtree
WAIT :=
EXTRA := read_exact.s
ifeq ($(CONFIG),subtree)
OPTIONS := --defsym subtree=1
else ifneq ($(CONFIG),staging)
$(error select staging or subtree)
endif
PRIVATE_PROFILE := yes
include ../fork.mk
callgrind: check
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	timeout 8 python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT) profile
