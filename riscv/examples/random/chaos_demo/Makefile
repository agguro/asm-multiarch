ROOT := ../../..
PROGRAM := chaos_demo
PROVIDER ?= libchaos
SAVE ?= preserve
VARIANT := $(PROVIDER)-$(SAVE)
BACKEND := $(ROOT)/lib/random/$(PROVIDER)
INCLUDES := $(ROOT)/include/linux.inc
SOURCES := main.s demo.s hex_legacy.s write_span.s
vpath hex_legacy.s $(ROOT)/lib/conversion
vpath write_span.s $(ROOT)/lib/io
vpath %.s $(BACKEND)
DEFINES = -al=$(@:.o=.lst) -I $(BACKEND) --defsym chaos_display=1 $(OPTIONS)
ifeq ($(SAVE),volatile)
OPTIONS := --defsym chaos_volatile=1
else ifneq ($(SAVE),preserve)
$(error SAVE must be preserve or volatile)
endif
ifeq ($(PROVIDER),liblcg)
SOURCES += liblcg.s
INCLUDES += $(BACKEND)/../seed.inc
else ifneq ($(PROVIDER),libchaos)
$(error PROVIDER must be libchaos or liblcg)
endif
CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
OUT := build/$(BUILD_MODE)/$(VARIANT)
OBJECTS := $(addprefix $(OUT)/,$(SOURCES:.s=.o))
ifeq ($(BUILD_MODE),debug)
OPTIONS += -g
else ifneq ($(BUILD_MODE),release)
$(error BUILD_MODE must be release or debug)
endif
.DELETE_ON_ERROR:
.PHONY: all check clean debug release
all: $(OUT)/chaos_demo $(OUT)/chaos_demo.a $(OUT)/chaos_demo.so
check: demo-check
clean:
	rm -rf build
debug release:
	$(MAKE) BUILD_MODE=$@ all
$(OUT)/%.o: %.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax $(MODE_FLAGS) --fatal-warnings -I $(ROOT)/include $(DEFINES) -o $@ $<
PARTS := $(filter-out $(OUT)/main.o,$(OBJECTS))
LINK = --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text
ORIGIN = -rpath '$$ORIGIN'
ifeq ($(PROVIDER),libchaos)
DEP := $(OUT)/libchaos.so
$(DEP): $(OUT)/libchaos.o
	$(CROSS)ld --no-relax -shared -soname libchaos.so -z defs -z text -z noexecstack -o $@ $<
endif
$(OUT)/caller.o: main.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax $(MODE_FLAGS) --fatal-warnings -I $(ROOT)/include $(DEFINES) --defsym verify=1 -o $@ $<
$(OUT)/chaos_demo.a: $(PARTS)
	$(CROSS)ar rcs $@ $^
$(OUT)/chaos_demo.so: $(PARTS) $(DEP)
	$(CROSS)ld --no-relax -shared -soname chaos_demo.so -z defs -z text -z noexecstack $(ORIGIN) -o $@ $^
$(OUT)/consumer: $(OUT)/caller.o $(OUT)/chaos_demo.a $(DEP)
	$(CROSS)ld $(LINK) $(ORIGIN) -o $@ $^
$(OUT)/dynamic: $(OUT)/caller.o $(OUT)/chaos_demo.so
	$(CROSS)ld $(LINK) $(ORIGIN) -rpath-link $(OUT) -o $@ $^
$(OUT)/chaos_demo: $(OBJECTS) $(DEP)
	$(CROSS)ld $(LINK) $(ORIGIN) -o $@ $^
.PHONY: demo-check test smoke variants test-all
demo-check: $(OUT)/chaos_demo $(OUT)/consumer $(OUT)/dynamic
	@set -e; for target in $^ $(OUT)/chaos_demo.so; do \
	    $(CROSS)readelf -Whldr $$target > $$target.headers; \
	    grep -q 'Machine:.*RISC-V' $$target.headers; \
	    grep -q 'GNU_STACK.* RW ' $$target.headers; \
	    ! grep -Eq 'TEXTREL|RWE' $$target.headers || exit 1; \
	done
	grep -q 'NEEDED.*chaos_demo.so' $(OUT)/dynamic.headers
ifeq ($(PROVIDER),libchaos)
	grep -q 'NEEDED.*libchaos.so' $(OUT)/chaos_demo.headers
else
	! grep -q NEEDED $(OUT)/chaos_demo.headers
endif
test smoke: demo-check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(OUT)/chaos_demo
test-all variants:
	@set -e; for provider in libchaos liblcg; do for save in preserve volatile; do \
	    for mode in release debug; do \
	        $(MAKE) PROVIDER=$$provider SAVE=$$save BUILD_MODE=$$mode test; \
	    done; \
	done; done
