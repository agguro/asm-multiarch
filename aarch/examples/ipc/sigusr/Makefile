PROGRAM := sigusr
WAIT :=
EXTRA := install_signal.s decimal_line.s
PRIVATE_PROFILE := yes
include ../fork.mk
callgrind: check
	@test "$$(uname -m)" = aarch64 || { echo 'Callgrind requires native AArch64'; exit 1; }
	timeout 10 python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT) profile
