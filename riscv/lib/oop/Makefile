ROOT := ../..
PROGRAM := probe
SOURCES := probe.s
RELOCATIONS := 5
TEST_COMMAND = timeout 5 $(QEMU) -L $(SYSROOT) $(TARGET)
include $(ROOT)/common/bit.mk
$(OUT)/bit.so: $(OUT)/bit.o
	$(CROSS)ld --no-relax -shared -z defs -z text -z noexecstack -o $@ $<
all: $(OUT)/bit.so
.PHONY: shared-check
shared-check: $(OUT)/bit.so
	$(CROSS)readelf -Wldr $< > $(OUT)/shared.headers
	! grep -Eq 'NEEDED|TEXTREL|R_RISCV_|RWE' $(OUT)/shared.headers
	$(CROSS)nm -D --defined-only $<
check: shared-check
