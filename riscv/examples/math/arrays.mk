ROOT := ../../..
CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
OUT := build/$(BUILD_MODE)
BIN := $(OUT)/addarrays-$(KIND)
KERNEL ?= $(OUT)/$(KIND)_addarrays.o
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include
LINK := --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -z defs
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
else ifneq ($(BUILD_MODE),release)
$(error select release or debug)
endif
.DELETE_ON_ERROR:
.PHONY: all check test smoke test-all clean debug release disasm size
all: $(BIN)
vpath %_addarrays.s $(ROOT)/lib/math/addarrays
vpath write_span.s $(ROOT)/lib/io
PROBE_SRC ?= main.s
TEST_SCRIPT ?= ../arrays.py
$(OUT)/probe.o: $(PROBE_SRC)
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) --defsym probe=1 -o $@ $<
$(OUT)/%.o: %.s
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -o $@ $<
$(OUT)/probe.o $(OUT)/main.o $(KERNEL) $(OUT)/write_span.o: Makefile ../arrays.mk ../arrays.inc $(ROOT)/include/linux.inc
$(BIN): $(OUT)/main.o $(KERNEL)
	$(CROSS)ld $(LINK) -o $@ $^ -L$(SYSROOT)/lib -l:libc.so.6
$(OUT)/probe: $(OUT)/probe.o $(KERNEL) $(OUT)/write_span.o
	$(CROSS)ld $(LINK) -o $@ $^
check: $(BIN) $(OUT)/probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/probe
	$(CROSS)readelf -Whldr $< > $(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q 'Type:.*DYN' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep -q 'NEEDED.*libc.so.6' $(OUT)/headers
	! grep -Eq 'TEXTREL|R_RISCV_(64|COPY)' $(OUT)/headers
	$(CROSS)objdump -dr $< >/dev/null
test smoke: check
	python3 -BE $(TEST_SCRIPT) $(BIN) $(KIND) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
debug release:
	$(MAKE) BUILD_MODE=$@ all
disasm: $(BIN)
	$(CROSS)objdump -dr $<
size: $(BIN)
	$(CROSS)size $<
clean:
	rm -rf build
