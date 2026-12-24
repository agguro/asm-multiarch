PROGRAM := sigint
WAIT :=
EXTRA := install_signal.s
PRIVATE_PROFILE := yes
include ../fork.mk
callgrind: check
	@test "$$(uname -m)" = aarch64 || { echo 'Callgrind requires native AArch64'; exit 1; }
	printf "sample\n" | timeout 6 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(OUT)/callgrind.out $(BIN)
