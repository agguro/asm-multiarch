ROOT := ../../..
PROGRAM := sudoku_solver
SOURCES := main.s $(ROOT)/lib/algorithms/sudoku.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk

$(DIR)/probe.so: $(DIR)/sudoku.o
	$(LD) -shared -Bsymbolic-functions -z text -z defs -z noexecstack -o $@ $^
check: $(DIR)/probe.so
test: check
	timeout 8 python3 -E test.py $(DIR)
smoke: check
	timeout 3 $(BIN)
