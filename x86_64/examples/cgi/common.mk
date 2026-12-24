ROOT := ../../..
SOURCES := main.s $(ROOT)/lib/io/write_span.s $(SUPPORT)
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../common.mk
.PHONY: again pristine install callgrind
again:
	+$(MAKE) -B all
pristine: clean
install: check
	install -Dm755 $(BIN) $(DIR)/site/bin/$(PROGRAM)
	install -Dm644 $(CLIENT) $(DIR)/site/html/$(notdir $(CLIENT))
test smoke: check
	timeout 8 python3 -B -E test.py $(BIN)
callgrind: check
	timeout 10 env -i $(PROFILE_ENV) valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN) </dev/null >/dev/null
