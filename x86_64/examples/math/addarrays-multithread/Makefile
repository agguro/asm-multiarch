ROOT := ../../..
PROGRAM := addarrays-multithread
LIB := $(ROOT)/lib/math/addarrays
SOURCES := main.s avx2_thread_bridge.s $(LIB)/generate_data.s $(LIB)/avx2_addarrays_float.s
PROGRAM_LIBS := -l:libc.so.6
EXPECTED_NEEDED := libc.so.6
include $(ROOT)/common/pie.mk
$(DIR)/worker.so: $(filter-out $(DIR)/main.o,$(OBJECTS))
	$(LD) -shared -Bsymbolic-functions -z text -z defs -z noexecstack -o $@ $^
test smoke: check $(DIR)/worker.so
	timeout 10 python3 -E test.py $(BIN)
