ROOT := ../../..
CONFIG ?= runtime
CROSS ?= riscv64-linux-gnu-
QEMU ?= qemu-riscv64
SYSROOT ?= /usr/riscv64-linux-gnu
LOADER ?= /lib/ld-linux-riscv64-lp64d.so.1
BUILD_MODE ?= release
ifeq ($(BUILD_MODE),debug)
FLAGS := -g
else ifneq ($(BUILD_MODE),release)
$(error select debug or release)
endif
OUT := build/$(BUILD_MODE)/$(CONFIG)
BIN := $(OUT)/$(PROGRAM)
FIXTURE := $(OUT)/fixture/libmysqlclient.so
MISSING := $(OUT)/missing/libmysqlclient.so
OBJECTS := $(addprefix $(OUT)/,main.o $(SUPPORT:.s=.o))
vpath %.s $(ROOT)/lib/system $(ROOT)/lib/io
LINK := -z noexecstack -z text -z defs
LIBS := -L$(SYSROOT)/lib -l:libc.so.6
TYPE := DYN
LAYOUT := -pie
ifeq ($(CONFIG),direct)
FLAGS += --defsym DIRECT=1
DEPENDENCY := $(FIXTURE)
LIBS := -L$(OUT)/fixture -lmysqlclient $(LIBS)
CLIENT_SONAME := libmysqlclient.so
else ifeq ($(CONFIG),system)
FLAGS += --defsym DIRECT=1
LIBS += -lmysqlclient
else ifneq ($(CONFIG),runtime)
$(error CONFIG must be runtime, direct or system)
endif
ifneq ($(CONFIG),runtime)
ifeq ($(FIXED_LAYOUT),yes)
TYPE := EXEC
LAYOUT := -no-pie
endif
endif

.DELETE_ON_ERROR:
.PHONY: all check test smoke variants test-all debug release disasm size clean
all: $(BIN)
$(OUT)/%.o: %.s Makefile ../mysql.mk ../mysql.inc $(HEADERS) $(ROOT)/include/linux.inc
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings $(FLAGS) -I $(ROOT)/include -o $@ $<
$(BIN): $(OBJECTS) $(DEPENDENCY)
	$(CROSS)ld --no-relax $(LINK) $(LAYOUT) --dynamic-linker $(LOADER) -o $@ $(OBJECTS) $(LIBS)
$(FIXTURE): $(FIXTURE_SOURCE) Makefile ../mysql.mk
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings $(FLAGS) -o $(@D)/fixture.o $<
	$(CROSS)ld --no-relax $(LINK) -shared -soname libmysqlclient.so -o $@ $(@D)/fixture.o $(FIXTURE_LIBS)
$(MISSING): ../mysql.mk
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -o $(@D)/empty.o /dev/null
	$(CROSS)ld --no-relax -shared -z noexecstack -o $@ $(@D)/empty.o
check: $(BIN)
	$(CROSS)readelf -Whldr $< >$(OUT)/headers
	grep -q 'Machine:.*RISC-V' $(OUT)/headers
	grep -q "Flags:.*double-float ABI" $(OUT)/headers
	grep -q 'Type:.*$(TYPE)' $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	grep -q 'NEEDED.*libc.so.6' $(OUT)/headers
	! grep -Eq 'TEXTREL|RPATH|RUNPATH' $(OUT)/headers
	$(CROSS)objdump -dr $< >/dev/null
ifneq ($(CONFIG),runtime)
	@test -n "$(CLIENT_SONAME)"
	grep NEEDED $(OUT)/headers | grep -Fq '[$(CLIENT_SONAME)]'
endif
ifeq ($(CONFIG),system)
test smoke:
	@echo 'System client execution excluded' >&2
	@exit 1
else
test smoke: check $(FIXTURE) $(MISSING)
	timeout 20 python3 -BE $(TEST_SCRIPT) $(BIN) $(QEMU) $(SYSROOT)
endif
variants test-all:
	$(MAKE) CONFIG=runtime BUILD_MODE=release test
	$(MAKE) CONFIG=runtime BUILD_MODE=debug test
	$(MAKE) CONFIG=direct BUILD_MODE=release test
	$(MAKE) CONFIG=direct BUILD_MODE=debug test
release debug:
	$(MAKE) BUILD_MODE=$@ all
disasm: $(BIN)
	$(CROSS)objdump -dr $<
size: $(BIN)
	$(CROSS)size $<
clean:
	rm -rf build
