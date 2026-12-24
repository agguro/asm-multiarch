ROOT := ../../..
CROSS ?= aarch64-linux-gnu-
QEMU ?= qemu-aarch64
SYSROOT ?= /usr/aarch64-linux-gnu
LOADER ?= /lib/ld-linux-aarch64.so.1
BUILD_MODE ?= release
BINDING ?= default
CONFIG ?= fixture
OUT := build/$(BUILD_MODE)/$(CONFIG)/$(BINDING)
BIN := $(OUT)/libexample
FLAGS := -march=armv8-a --fatal-warnings -I $(ROOT)/include
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
endif
# An explicit fixture dependency lets RUNPATH locate the transitive data DSO.
ifeq ($(CONFIG),fixture)
MAJOR := $(OUT)/libmajor.so
endif
.DELETE_ON_ERROR:
.PHONY: all libraries check test smoke test-all variants debug release size disasm clean
all: $(BIN)
libraries:
	$(MAKE) -C $(ROOT)/lib/static BUILD_MODE=$(BUILD_MODE) OUT=$(abspath $(OUT)) $(abspath $(OUT))/libstatic.a
	$(MAKE) -C $(ROOT)/lib/shared BUILD_MODE=$(BUILD_MODE) BINDING=$(BINDING) CONFIG=$(CONFIG) OUT=$(abspath $(OUT)) all
$(OUT)/main.o: main.s Makefile $(ROOT)/include/linux.inc
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -al=$(@:.o=.lst) -o $@ $<
$(BIN): $(OUT)/main.o libraries
	$(CROSS)ld -pie --dynamic-linker $(LOADER) -z noexecstack -z text -z defs -z relro -rpath '$$ORIGIN' -o $@ $< $(OUT)/libstatic.a $(OUT)/libshared.so $(MAJOR) -L$(SYSROOT)/lib -rpath-link $(SYSROOT)/lib -l:libc.so.6
check: all
	$(CROSS)readelf -Whldr $(BIN) >$(OUT)/headers
	grep -q 'Machine:.*AArch64' $(OUT)/headers
	grep -q 'FLAGS_1.*PIE' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep -q 'NEEDED.*libshared.so' $(OUT)/headers
	grep -q 'ABS64.*versionstring1' $(OUT)/headers
	! grep -Eq 'COPY|TEXTREL|BIND_NOW' $(OUT)/headers
	$(CROSS)nm $(BIN) | grep -q ' T writestring$$'
test smoke: check
	python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
test-all variants:
	@set -e; for b in default symbolic; do \
	    $(MAKE) BUILD_MODE=release BINDING=$$b test; \
	    $(MAKE) BUILD_MODE=debug BINDING=$$b test; \
	done
debug release:
	$(MAKE) BUILD_MODE=$@ all
size: all
	$(CROSS)size $(BIN)
disasm: all
	$(CROSS)objdump -dr $(BIN)
clean:
	rm -rf build
