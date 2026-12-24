PROGRAM := sigint
include ../signal.mk
.PHONY: callgrind
callgrind: check
	printf "sample\n" | timeout 6 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN)
