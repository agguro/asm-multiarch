CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
BINDING ?= default
CONFIG ?= fixture
OUT := build/$(BUILD_MODE)/$(CONFIG)/$(BINDING)
FLAGS := -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings
LINK := -z relro -z text -z defs -z noexecstack
ifeq ($(BUILD_MODE),debug)
FLAGS += -g
else ifneq ($(BUILD_MODE),release)
$(error select debug or release)
endif
ifeq ($(BINDING),symbolic)
BIND := -Bsymbolic
else ifneq ($(BINDING),default)
$(error select default or symbolic)
endif
ifeq ($(CONFIG),fixture)
GLIB := libmajor.so
FIXTURE := $(OUT)/$(GLIB)
else ifeq ($(CONFIG),system)
GLIB := libglib-2.0.so.0
else
$(error select fixture or system)
endif
LIBS := -L$(OUT) -L$(SYSROOT)/lib -l:$(GLIB) -l:libc.so.6
SONAME := libshared.so
SO := $(OUT)/$(SONAME).1.0.0
LINKS := $(addprefix $(OUT)/,libshared.so libshared.so.1 libshared.so.1.0 shared.so)
.PHONY: all shortcuts release debug check test smoke test-all disasm size clean
.DELETE_ON_ERROR:
all shortcuts: $(LINKS)
release debug:
	$(MAKE) BUILD_MODE=$@ all
$(OUT)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(CROSS)as $(FLAGS) -al=$(@:.o=.lst) -o $@ $<
$(OUT)/libmajor.so: $(OUT)/fixture.o
	$(CROSS)ld --no-relax -shared -soname $(@F) $(LINK) -o $@ $<
$(SO): $(OUT)/shared.o $(FIXTURE)
	$(CROSS)ld --no-relax $(BIND) -shared -soname $(SONAME) $(LINK) -o $@ $< $(LIBS)
$(LINKS): $(SO)
	ln -sfn $(notdir $<) $@
$(OUT)/probe: $(OUT)/probe.o $(OUT)/libshared.so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) $(LINK) -o $@ $^ $(LIBS)
check: all $(OUT)/probe
	$(CROSS)readelf -Whldr $(SO) >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep SONAME $(OUT)/headers | grep -Fq '[$(SONAME)]'
	! grep -Eq 'TEXTREL|RPATH|RUNPATH' $(OUT)/headers
	test "$$($(CROSS)nm -D --defined-only $(SO) | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "getversion getversionstring1 getversionstring2 printversionstring1 printversionstring2 versionstring1"
	$(CROSS)objdump -dr $(OUT)/shared.o >/dev/null
test smoke: check
	python3 -BE test.py $(OUT) $(QEMU) $(SYSROOT) $(GLIB) $(CROSS)
test-all:
	@set -e; for b in default symbolic; do \
	    $(MAKE) BUILD_MODE=release BINDING=$$b test; \
	    $(MAKE) BUILD_MODE=debug BINDING=$$b test; \
	done
disasm: all
	$(CROSS)objdump -dr $(OUT)/shared.o
size: all
	$(CROSS)size $(SO)
clean:
	rm -rf build
