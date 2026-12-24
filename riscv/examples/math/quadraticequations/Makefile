CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
LINK ?= dynamic
ROOT := ../../..
OUT := build/$(BUILD_MODE)/$(LINK)
BIN := $(OUT)/quadraticequations
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include
LD_FLAGS := --no-relax -pie -z text -z noexecstack -z defs
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
else ifeq ($(BUILD_MODE),release)
LD_FLAGS += -s
else
$(error select debug or release)
endif
ifeq ($(LINK),static)
LD_FLAGS += --no-dynamic-linker
else ifeq ($(LINK),dynamic)
LD_FLAGS += --dynamic-linker $(LOADER)
else
$(error select dynamic or static)
endif
vpath %.s $(ROOT)/lib/cgi $(ROOT)/lib/io
.DELETE_ON_ERROR:
.PHONY: all check test smoke test-all variants debug release size disasm probe clean
all: $(BIN)
$(OUT)/%.o: %.s Makefile request.inc fraction.inc $(ROOT)/include/linux.inc
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -al=$(@:.o=.lst) -o $@ $<
$(BIN): $(addprefix $(OUT)/,main.o post.o environment.o write_span.o)
	$(CROSS)ld $(LD_FLAGS) -o $@ $^
check: all
	$(CROSS)readelf -Whldr $(BIN) >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q 'FLAGS_1.*PIE' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	! grep -Eq 'NEEDED|TEXTREL|R_RISCV_' $(OUT)/headers
test smoke: check
	timeout 35 python3 -BE test.py $(BIN) $(QEMU) $(SYSROOT)
test-all variants:
	@set -e; for link in dynamic static; do \
	    $(MAKE) BUILD_MODE=release LINK=$$link test; \
	    $(MAKE) BUILD_MODE=debug LINK=$$link test; \
	done
debug release:
	$(MAKE) BUILD_MODE=$@ all
size: all
	$(CROSS)size $(BIN)
disasm: all
	$(CROSS)objdump -dr $(BIN)
clean:
	rm -rf build
$(OUT)/probe: $(OUT)/probe.o $(OUT)/write_span.o
	$(CROSS)ld $(LD_FLAGS) -o $@ $^
probe: $(OUT)/probe
	python3 -BE probe.py $(QEMU) $(SYSROOT) $<
test: probe
