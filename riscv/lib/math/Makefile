ROOT := ../..
PROGRAM := probe
SOURCES := probe.s write_span.s read_exact.s
INCLUDES := $(ROOT)/include/linux.inc
vpath %.s ../io
include $(ROOT)/common/program.mk
LIBRARY := math
MODULES := $(OUT)/josephus.o $(OUT)/nlz_bisect.o $(OUT)/popcount.o $(OUT)/nlz.o $(OUT)/signed_rotate.o $(OUT)/xorshift_step.o $(OUT)/decimal.o
include $(ROOT)/common/module.mk
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)
$(OUT)/bit_probe: $(OUT)/bit_probe.o $(OUT)/write_span.o $(OUT)/math.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: bit-test
bit-test: $(OUT)/bit_probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
	python3 -BE bit_test.py $(QEMU) $(SYSROOT) $<
test smoke: bit-test
SHUFFLES := fisher_yates_shuffle sattolo_shuffle merge_shuffle
SHUF := $(addprefix $(OUT)/,$(addsuffix .o,$(SHUFFLES)))
FIX := $(addprefix $(OUT)/fixed/,$(addsuffix .o,$(SHUFFLES)))
$(OUT)/fixed/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings $(MODE_FLAGS) --defsym TEST_TICK=985 -o $@ $<
all: $(OUT)/shuffle.a $(OUT)/shuffle.so
$(OUT)/shuffle.a: $(SHUF)
	$(CROSS)ar rcs $@ $^
$(OUT)/shuffle.so: $(SHUF)
$(OUT)/shuffle-fixed.so: $(FIX)
$(OUT)/shuffle.so $(OUT)/shuffle-fixed.so:
	$(CROSS)ld --no-relax -shared -z text -z defs -z noexecstack -o $@ $^
$(OUT)/live: $(OUT)/shuffle_probe.o $(OUT)/write_span.o $(OUT)/shuffle.a
$(OUT)/fixed-probe: $(OUT)/shuffle_probe.o $(OUT)/write_span.o $(FIX)
$(OUT)/live $(OUT)/fixed-probe:
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: shuffle-check shuffle-test shuffle-smoke shuffle-size shuffle-disasm
shuffle-check: $(OUT)/shuffle.so $(OUT)/shuffle-fixed.so $(OUT)/live $(OUT)/fixed-probe
	@set -e; for lib in $(OUT)/shuffle*.so; do \
	  $(CROSS)readelf -Wldr $$lib >$$lib.headers; \
	  grep -q 'GNU_STACK.* RW ' $$lib.headers; \
	  ! grep -Eq 'TEXTREL|NEEDED|R_RISCV_' $$lib.headers || exit 1; \
	  test "$$($(CROSS)nm -D --defined-only $$lib | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "$(sort $(SHUFFLES))"; done
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/live
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/fixed-probe
shuffle-test shuffle-smoke: shuffle-check
	python3 -BE shuffle_test.py $(QEMU) $(SYSROOT) $(OUT)
shuffle-size: $(SHUF)
	$(CROSS)size $^
shuffle-disasm: $(SHUF)
	$(CROSS)objdump -dr $^
check: shuffle-check
test smoke: shuffle-test
size: shuffle-size
disasm: shuffle-disasm
$(OUT)/decimal_probe: $(OUT)/decimal_probe.o $(OUT)/write_span.o $(OUT)/math.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: decimal-test
decimal-test: $(OUT)/decimal_probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $<
	python3 -BE decimal_test.py $(QEMU) $(SYSROOT) $<
test smoke: decimal-test
