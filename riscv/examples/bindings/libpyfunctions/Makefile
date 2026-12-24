ROOT := ../../..
CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
AS = $(CROSS)as
LD = $(CROSS)ld
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
VARIANT ?= got
ifeq ($(VARIANT),got)
WITH_GOT := 1
else ifeq ($(VARIANT),staging)
WITH_GOT := 0
else
$(error VARIANT must be got or staging)
endif
ifeq ($(MODE),debug)
DEBUG_FLAGS := -g
else ifneq ($(MODE),release)
$(error MODE must be debug or release)
endif
DIR := build/$(MODE)/$(VARIANT)
OBJ := $(DIR)/libpyfunctions.o
SONAME := libpyfunctions.so
SO := $(DIR)/$(SONAME).1.0.0
LINKS := $(DIR)/$(SONAME) $(DIR)/$(SONAME).1 $(DIR)/$(SONAME).1.0
.PHONY: all release debug check test smoke test-all demo disasm size clean
.DELETE_ON_ERROR:
all: $(LINKS)
release debug:
	+$(MAKE) MODE=$@ all
$(OBJ): libpyfunctions.s Makefile
	@mkdir -p $(@D)
	$(AS) -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings --noexecstack $(DEBUG_FLAGS) --defsym WITH_GOT=$(WITH_GOT) -o $@ $<
$(SO): $(OBJ)
	$(LD) --no-relax -shared -soname $(SONAME) -z text -z defs -z noexecstack -o $@ $<
$(LINKS): $(SO)
	ln -sfn $(notdir $<) $@
$(DIR)/probe.o: probe.s $(ROOT)/include/linux.inc Makefile
	@mkdir -p $(@D)
	$(AS) -march=rv64gc -mabi=lp64d -fPIC -mno-relax -I $(ROOT)/include $(DEBUG_FLAGS) -o $@ $<
$(DIR)/write_span.o: $(ROOT)/lib/io/write_span.s $(ROOT)/include/linux.inc Makefile
	@mkdir -p $(@D)
	$(AS) -march=rv64gc -mabi=lp64d -fPIC -mno-relax -I $(ROOT)/include $(DEBUG_FLAGS) -o $@ $<
$(DIR)/probe: $(DIR)/probe.o $(DIR)/write_span.o $(DIR)/$(SONAME)
	$(LD) --no-relax -pie -z text -z noexecstack --dynamic-linker /lib/ld-linux-riscv64-lp64d.so.1 -o $@ $^
check: all $(DIR)/probe
	@$(CROSS)readelf -hW $(SO) | grep -q 'Machine:.*RISC-V'
	@$(CROSS)readelf -lW $(SO) | grep -q 'GNU_STACK.* RW '
	@$(CROSS)readelf -dW $(SO) | grep SONAME | grep -Fq '[$(SONAME)]'
	@! $(CROSS)readelf -dW $(SO) | grep -Eq 'TEXTREL|NEEDED|RPATH|RUNPATH'
	@test "$$($(CROSS)nm -D --defined-only $(SO) | awk '{print $$3}')" = square
	@$(CROSS)objdump -dr $(OBJ) >/dev/null
	@$(CROSS)readelf -rW $(OBJ) $(SO) >/dev/null
test smoke: check
	python3 -BE test.py $(DIR) $(QEMU) $(SYSROOT)
	@$(CROSS)readelf -Wd $(DIR)/probe | grep NEEDED | grep -Fq '[$(SONAME)]'
demo: all
	python3 -EB main.py $(MODE) $(VARIANT)
test-all:
	+$(MAKE) MODE=release VARIANT=got test
	+$(MAKE) MODE=debug VARIANT=got test
	+$(MAKE) MODE=release VARIANT=staging test
	+$(MAKE) MODE=debug VARIANT=staging test
disasm: all
	$(CROSS)objdump -dr $(OBJ)
size: all
	$(CROSS)size $(OBJ)
clean:
	$(RM) -r build
