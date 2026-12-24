ROOT := ../../..
CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
PICTURES := $(ROOT)/examples/gui/gtk3/resources/pictures
INCLUDES := $(ROOT)/include/macros/gtk_window.inc
NEEDED := libgtk-3.so.0 libgobject-2.0.so.0 libc.so.6 $(EXTRA_LIBS)
ifeq ($(LOGO),yes)
INCLUDES += $(ROOT)/include/macros/gtk_logo.inc $(PICTURES)/logo.png
NEEDED += libgdk_pixbuf-2.0.so.0
endif
BUILD_MODE ?= $(if $(MODE),$(MODE),release)
VARIANT ?= default
CONFIGS ?= $(VARIANT)
OUT := build/$(BUILD_MODE)/$(VARIANT)
BIN := $(OUT)/$(PROGRAM)
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include -I $(PICTURES)
LAYOUT := -pie
TYPE := DYN
ifeq ($(VARIANT),historical)
LAYOUT := -no-pie
TYPE := EXEC
endif
ifeq ($(BUILD_MODE),debug)
LISTING = -al=$(@:.o=.lst)
FLAGS += -g
else ifeq ($(BUILD_MODE),release)
STRIP := -s
else
$(error select debug or release)
endif
.DELETE_ON_ERROR:
.PHONY: all link check test smoke gui-test debug release clean test-all variants size disasm object
all: check
SOURCES ?= main.s
OBJECTS := $(addprefix $(OUT)/,$(SOURCES:.s=.o))
$(OUT)/%.o: %.s Makefile $(ROOT)/common/gtk_window.mk $(INCLUDES) $(ASSETS)
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) $(LISTING) $(OPTIONS) -o $@ $<
$(OUT)/checked.o: $(OBJECTS)
	$(CROSS)ld --no-relax -r -o $@ $^
object: $(OUT)/checked.o
	$(CROSS)readelf -WhSr $< >$(OUT)/sections
	grep -q 'Machine:.*RISC-V' $(OUT)/sections
	grep -q 'Flags:.*double-float ABI' $(OUT)/sections
	grep -q 'Type:.*REL ' $(OUT)/sections
	grep -q '.note.GNU-stack' $(OUT)/sections
	$(CROSS)nm $< | grep -q ' T _start$$'
	$(CROSS)objdump -dr $< >$(OUT)/disassembly
	python3 -BE $(ROOT)/tools/gui_object.py $(CROSS) $< $(NEEDED)
	python3 -BE -c 'from pathlib import Path; p=Path("../../../tests/gui/window.py"); compile(p.read_text(), str(p), "exec")'
$(BIN): $(OBJECTS)
	$(CROSS)ld --no-relax $(LAYOUT) $(STRIP) --dynamic-linker $(LOADER) -z noexecstack -z text -z defs -o $@ $^ -L$(SYSROOT)/lib -L$(SYSROOT)/usr/lib/riscv64-linux-gnu $(addprefix -l:,$(NEEDED))
link: $(BIN)
	$(CROSS)readelf -Whldr $< >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q 'Flags:.*double-float ABI' $(OUT)/headers
	grep -q 'Type:.*$(TYPE)' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	! grep -Eq 'TEXTREL|RPATH|RUNPATH' $(OUT)/headers
	@for lib in $(NEEDED); do grep -Fq "[$$lib]" $(OUT)/headers || exit 1; done
test smoke gui-test: object link
	timeout 60 python3 -BE $(ROOT)/tests/gui/window.py $(BIN) $(QEMU) $(SYSROOT)
check: object
	@for lib in $(NEEDED); do \
	    if ! test -f "$(SYSROOT)/lib/$$lib" && ! test -f "$(SYSROOT)/usr/lib/riscv64-linux-gnu/$$lib"; then \
	        echo "$(BIN) ASSEMBLED only, DEPENDENCY_MISSING $$lib, GUI NOT_RUN"; exit 0; \
	    fi; done; $(MAKE) link
test-all variants:
	@set -e; for v in $(CONFIGS); do for mode in release debug; do \
	    $(MAKE) VARIANT=$$v BUILD_MODE=$$mode check; \
	    if test -f "$(SYSROOT)/lib/libgtk-3.so.0" || test -f "$(SYSROOT)/usr/lib/riscv64-linux-gnu/libgtk-3.so.0"; then \
	        $(MAKE) VARIANT=$$v BUILD_MODE=$$mode gui-test; \
	    fi; done; done
debug release:
	$(MAKE) BUILD_MODE=$@ check
size: $(OUT)/checked.o
	$(CROSS)size $<
disasm: $(OUT)/checked.o
	$(CROSS)objdump -dr $<
clean:
	rm -rf build
