ROOT := ../..
PROGRAM := local_probe
SOURCES := local_probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc $(ROOT)/include/linux/file.inc $(ROOT)/include/networking/socket.inc
vpath write_span.s ../io
include $(ROOT)/common/program.mk
LIBRARY := local
MODULES := $(OUT)/local.o
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE local_test.py $(QEMU) $(SYSROOT) $(BIN)

$(OUT)/ipv4.a: $(OUT)/ipv4.o
	$(CROSS)ar rcs $@ $^
$(OUT)/ipv4.so: $(OUT)/ipv4.o
	$(CROSS)ld --no-relax -shared -z defs -z text -z noexecstack -o $@ $^
$(OUT)/ipv4_probe: $(OUT)/ipv4_probe.o $(OUT)/write_span.o $(OUT)/ipv4.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
all: $(OUT)/ipv4.so $(OUT)/ipv4_probe
.PHONY: ipv4-check ipv4-test
ipv4-check: $(OUT)/ipv4_probe $(OUT)/ipv4.so
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
	$(CROSS)readelf -Wldr $(OUT)/ipv4.so > $(OUT)/ipv4.headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/ipv4.headers
	! grep -Eq 'TEXTREL|NEEDED|R_RISCV_' $(OUT)/ipv4.headers
	$(CROSS)nm -D --defined-only $(OUT)/ipv4.so
ipv4-test: ipv4-check
	python3 -BE ipv4_test.py $(QEMU) $(SYSROOT) $(OUT)/ipv4_probe
check: ipv4-check
test smoke: ipv4-test
