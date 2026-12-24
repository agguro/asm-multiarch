CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
BUILD_MODE ?= release
OUT := build/$(BUILD_MODE)
BIN := $(OUT)/hello
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I ../../../include
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
LIB := $(OUT)/libhello-dev.a
else ifeq ($(BUILD_MODE),release)
STRIP := -s
LIB := $(OUT)/libhello.a
else
$(error select debug or release)
endif
.DELETE_ON_ERROR:
.PHONY: all check test smoke test-all callgrind debug release size disasm clean
all: $(BIN)
$(OUT)/%.o: %.s Makefile ../../../include/linux.inc
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -al=$(@:.o=.lst) -o $@ $<
$(LIB): $(OUT)/libhello.o
	$(CROSS)ar rcs $@ $<
$(BIN): $(OUT)/hello.o $(LIB)
	$(CROSS)ld --no-relax -pie --no-dynamic-linker -z text -z defs -z noexecstack $(STRIP) -o $@ $^
check: all
	$(CROSS)readelf -Whldr $(BIN) >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q 'FLAGS_1.*PIE' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	! grep -Eq 'INTERP|NEEDED|TEXTREL|R_RISCV_' $(OUT)/headers
	test "$$($(CROSS)nm -g --defined-only $(LIB) | awk '/ T / {print $$3}' | LC_ALL=C sort | xargs)" = 'Exit WriteString'
	$(CROSS)objdump -dr $(LIB) >/dev/null
test smoke: check
	python3 -BE test.py $(BIN) $(QEMU)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
debug release:
	$(MAKE) BUILD_MODE=$@ all
callgrind:
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	$(MAKE) BUILD_MODE=debug check
	timeout 15 python3 -BE test.py build/debug/hello --callgrind
size: all
	$(CROSS)size $(BIN)
disasm: all
	$(CROSS)objdump -dr $(BIN)
clean:
	rm -rf build
