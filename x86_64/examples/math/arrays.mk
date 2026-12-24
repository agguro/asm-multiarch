ROOT := ../../..
PROGRAM := addarrays-$(KIND)
SOURCES := main.s $(ROOT)/lib/math/addarrays/$(KIND)_addarrays.s
INCLUDES := ../arrays.inc
PROGRAM_LIBS := -l:libc.so.6
EXPECTED_NEEDED := libc.so.6
include $(ROOT)/common/pie.mk
$(OBJECTS): ../arrays.mk
$(DIR)/kernel.so: $(DIR)/$(KIND)_addarrays.o
	$(LD) -shared -z text -z defs -z noexecstack -o $@ $<
test smoke: $(DIR)/kernel.so check
	timeout 6 python3 -E ../arrays.py $(BIN) $(KIND)
