CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
VARIANT ?= redirect
OUT := build/$(BUILD_MODE)/$(VARIANT)
BIN := $(OUT)/hello
SO := $(OUT)/libhello.so
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I ../../../include
LINK := -z noexecstack -z defs -z text -z relro -z now
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
else ifneq ($(BUILD_MODE),release)
$(error select debug or release)
endif
ifeq ($(VARIANT),redirect)
FLAGS += --defsym REDIRECT=1
else ifeq ($(VARIANT),copy)
FLAGS += --defsym REDIRECT=0
else
$(error select redirect or copy)
endif
.DELETE_ON_ERROR:
.PHONY: all check test smoke test-all variants callgrind again debug release size disasm clean
all: $(BIN)
$(OUT)/%.o: %.s Makefile ../../../include/linux.inc
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -al=$(@:.o=.lst) -o $@ $<
$(SO).1.0: $(OUT)/libhello.o
	$(CROSS)ld --no-relax -shared -Bsymbolic -soname libhello.so $(LINK) -o $@ $<
$(SO): $(SO).1.0
	ln -sfn $(notdir $<) $@
$(BIN) $(OUT)/pointer_probe: $(OUT)/%: $(OUT)/%.o $(SO)
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) $(LINK) -rpath '$$ORIGIN' -o $@ $^
check: all $(OUT)/pointer_probe
	$(CROSS)readelf -Whldr $(SO) >$(OUT)/headers
	grep -q 'GNU_RELRO' $(OUT)/headers
	! grep -Eq 'NEEDED|TEXTREL' $(OUT)/headers
	$(CROSS)readelf -Whldr $(BIN) >$(OUT)/client
	grep -q 'FLAGS_1.*PIE' $(OUT)/client
	grep -q 'Machine:.*RISC-V' $(OUT)/client
	grep -q 'NEEDED.*libhello.so' $(OUT)/client
	! grep -Eq 'COPY|TEXTREL' $(OUT)/client
test smoke: check
	timeout 5 $(QEMU) -L $(SYSROOT) $(OUT)/pointer_probe
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT) $(CROSS)
test-all variants:
	@set -e; for v in redirect copy; do \
	    $(MAKE) BUILD_MODE=release VARIANT=$$v test; \
	    $(MAKE) BUILD_MODE=debug VARIANT=$$v test; \
	done
debug release:
	$(MAKE) BUILD_MODE=$@ all
again:
	$(MAKE) -B all
callgrind:
	@test "$$(uname -m)" = riscv64 || { echo 'Callgrind requires native RISC-V 64'; exit 1; }
	$(MAKE) BUILD_MODE=debug check
	timeout 15 python3 -BE test.py build/debug/$(VARIANT)/hello $(QEMU) $(SYSROOT) $(CROSS) --callgrind
size: all
	$(CROSS)size $(BIN)
disasm: all
	$(CROSS)objdump -dr $(BIN)
clean:
	rm -rf build
