# Include after defining ROOT, PROGRAM and SOURCES. Each distinct set of
# assembler definitions needs a distinct VARIANT in the local Makefile.
CROSS ?= aarch64-linux-gnu-
QEMU ?= qemu-aarch64
SYSROOT ?= /usr/aarch64-linux-gnu
LOADER ?= /lib/ld-linux-aarch64.so.1
BUILD_MODE ?= release
VARIANT ?= default
ifeq ($(BUILD_MODE),debug)
MODE_FLAGS := -g
else ifneq ($(BUILD_MODE),release)
$(error BUILD_MODE must be debug or release)
endif
OUT := build/$(BUILD_MODE)/$(VARIANT)
BIN := $(OUT)/$(PROGRAM)
OBJECTS := $(SOURCES:%.s=$(OUT)/%.o)
RUN := timeout 5 $(QEMU) -L $(SYSROOT)
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:
.PHONY: all check disasm size clean debug release
all: $(BIN)
$(OUT)/%.o: %.s Makefile $(ROOT)/common/program.mk $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as -march=armv8-a --fatal-warnings -I $(ROOT)/include $(MODE_FLAGS) $(DEFINES) -o $@ $<
$(BIN): $(OBJECTS)
	$(CROSS)ld -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
check: $(BIN)
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
disasm: $(BIN)
	$(CROSS)objdump -dr $<
size: $(BIN)
	$(CROSS)size $<
debug release:
	$(MAKE) BUILD_MODE=$@ all
clean:
	rm -rf build
