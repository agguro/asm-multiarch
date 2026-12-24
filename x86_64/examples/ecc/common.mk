ROOT := ../../..
SOURCES := main.s $(ROUTINES) $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk
AS_OPTIONS += -al=$(@:.o=.lst)
$(OBJECTS): ../common.mk
.PHONY: callgrind
$(DIR)/functions.so: $(addprefix $(DIR)/,$(notdir $(ROUTINES:.s=.o)))
	$(LD) -shared -z noexecstack -z defs -z text -o $@ $^
test smoke: check $(DIR)/functions.so
	timeout 8 python3 test.py $(BIN) $(DIR)/functions.so
callgrind: check
	timeout 8 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes --callgrind-out-file=$(DIR)/callgrind.out $(BIN)
