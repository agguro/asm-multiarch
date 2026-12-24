CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
CONFIG ?= fixture
OUT := build/$(BUILD_MODE)/$(CONFIG)
BIN := $(OUT)/$(PROGRAM)
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
else ifneq ($(BUILD_MODE),release)
$(error select debug or release)
endif
LIBC := -L$(SYSROOT)/lib -l:libc.so.6
LINK := -z noexecstack -z text -z defs -z relro -z now
ifeq ($(CONFIG),fixture)
CLIENT := $(OUT)/libfixture.so
SONAME := libfixture.so
else ifeq ($(CONFIG),system)
SONAME := libX11.so.6
else
$(error select fixture or system)
endif
.DELETE_ON_ERROR:
.PHONY: all check test smoke test-all strip debug release size disasm clean
all: $(BIN)
$(OUT)/%.o: %.s Makefile ../xlib.mk ../display.inc ../../../include/macros/xlib.inc
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -I ../../../include -al=$(@:.o=.lst) -o $@ $<
$(OUT)/libfixture.so: $(OUT)/fixture.o
	$(CROSS)ld --no-relax $(LINK) -shared -soname $(@F) -o $@ $< $(LIBC)
$(BIN): $(OUT)/main.o $(CLIENT)
	$(CROSS)ld --no-relax $(LINK) $(if $(filter release,$(BUILD_MODE)),-s) -pie --dynamic-linker $(LOADER) -o $@ $< -L$(OUT) -L$(SYSROOT)/lib -l:$(SONAME) $(EXTRA_LIBS)
check: $(BIN)
	$(CROSS)readelf -Whldr $< >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q "Flags:.*double-float ABI" $(OUT)/headers
	grep -q 'Type:.*DYN' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep NEEDED $(OUT)/headers | grep -Fq '[$(SONAME)]'
	! grep -Eq 'TEXTREL|RPATH|RUNPATH' $(OUT)/headers
	$(CROSS)objdump -dr $< >/dev/null
test smoke: check
	timeout 20 python3 -BE $(SCRIPT) $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
release debug:
	$(MAKE) BUILD_MODE=$@ all
strip: release
	$(CROSS)strip -s -o build/release/$(CONFIG)/$(PROGRAM).stripped build/release/$(CONFIG)/$(PROGRAM)
size: $(BIN)
	$(CROSS)size $<
disasm: $(BIN)
	$(CROSS)objdump -dr $<
clean:
	rm -rf build
SCRIPT = $(if $(filter system,$(CONFIG)),../../../tests/gui/$(PROGRAM).py,test.py)
.PHONY: gui-test
gui-test:
	$(MAKE) CONFIG=system test
