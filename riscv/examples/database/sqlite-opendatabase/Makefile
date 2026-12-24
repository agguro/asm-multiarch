CROSS ?= riscv64-linux-gnu-
SYSROOT ?= /usr/riscv64-linux-gnu
QEMU ?= qemu-riscv64
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
CONFIG ?= fixture
OUT := build/$(BUILD_MODE)/$(CONFIG)
BIN := $(OUT)/sqlite-opendatabase
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
else ifneq ($(BUILD_MODE),release)
$(error select debug or release)
endif
LINK := -z text -z noexecstack -z defs
LIBC := -L$(SYSROOT)/lib -l:libc.so.6
ifeq ($(CONFIG),fixture)
SONAME := libsqlite_fixture.so
CLIENT := $(OUT)/$(SONAME)
else ifeq ($(CONFIG),system)
SONAME := libsqlite3.so.0
else
$(error select system or fixture)
endif
.DELETE_ON_ERROR:
.PHONY: all check test test-all release debug size disasm clean
all: $(BIN)
$(OUT)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -al=$(@:.o=.lst) -o $@ $<
$(OUT)/libsqlite_fixture.so: $(OUT)/fixture.o
	$(CROSS)ld --no-relax $(LINK) -shared -soname $(@F) -o $@ $< $(LIBC)
$(BIN): $(OUT)/main.o $(CLIENT)
	$(CROSS)ld --no-relax $(LINK) -pie --dynamic-linker $(LOADER) -o $@ $< -L$(OUT) -L$(SYSROOT)/lib -l:$(SONAME) $(LIBC)
check: $(BIN)
	$(CROSS)readelf -Whldr $< >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q "Flags:.*double-float ABI" $(OUT)/headers
	grep -q 'Type:.*DYN' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep NEEDED $(OUT)/headers | grep -Fq '[$(SONAME)]'
	grep -q 'NEEDED.*libc.so.6' $(OUT)/headers
	! grep -Eq 'TEXTREL|RPATH|RUNPATH' $(OUT)/headers
	$(CROSS)objdump -dr $< >/dev/null
test: check
	timeout 20 python3 -BE $(CONFIG)_test.py $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
release debug:
	$(MAKE) BUILD_MODE=$@ all
size: $(BIN)
	$(CROSS)size $<
disasm: $(BIN)
	$(CROSS)objdump -dr $<
clean:
	rm -rf build
