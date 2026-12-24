# Method tables require loader-applied relative relocations in writable data.
CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
CONFIG ?= default
OUT := build/$(BUILD_MODE)/$(CONFIG)
BIN := $(OUT)/$(PROGRAM)
OBJECTS := $(addprefix $(OUT)/,$(SOURCES:.s=.o))
vpath bit.s $(ROOT)/lib/oop
vpath write_span.s $(ROOT)/lib/io
ifeq ($(BUILD_MODE),debug)
OPTIONS += -g
else ifneq ($(BUILD_MODE),release)
$(error CONFIG requires release or debug BUILD_MODE)
endif
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:
.PHONY: all clean check again test-all test smoke release debug variants
all: $(BIN)
$(OUT)/%.o: %.s Makefile $(ROOT)/common/bit.mk $(ROOT)/include/oop/bit.inc $(ROOT)/include/linux.inc $(HEADERS)
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include $(OPTIONS) -al=$(@:.o=.list) -o $@ $<
$(OUT)/bit.a: $(OUT)/bit.o
	$(CROSS)ar rcs $@ $^
$(BIN): $(OBJECTS) $(OUT)/bit.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
check: $(BIN)
	$(CROSS)readelf -Whldr $< > $(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q 'Requesting program interpreter: $(LOADER)' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep -q 'FLAGS_1.*PIE' $(OUT)/headers
	! grep -Eq 'TEXTREL|NEEDED|RWE' $(OUT)/headers
	test "$$(grep -c R_RISCV_RELATIVE $(OUT)/headers)" = $(RELOCATIONS)
	test "$$(grep -c R_RISCV_ $(OUT)/headers)" = $(RELOCATIONS)
ifeq ($(BUILD_MODE),release)
TARGET := $(BIN).stripped
$(TARGET): $(BIN)
	$(CROSS)strip -o $@ $<
all: $(TARGET)
else
TARGET := $(BIN)
endif
test smoke: check $(TARGET)
	$(TEST_COMMAND)
CONFIGS ?= default
test-all variants:
	@set -e; for config in $(CONFIGS); do \
	    $(MAKE) CONFIG=$$config BUILD_MODE=release test; \
	    $(MAKE) CONFIG=$$config BUILD_MODE=debug test; \
	done
again:
	$(MAKE) -B all
release debug:
	$(MAKE) BUILD_MODE=$@ all
clean:
	rm -rf build
