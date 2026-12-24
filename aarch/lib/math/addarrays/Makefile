ROOT := ../../..
PROGRAM := probe
SOURCES := probe.s write_span.s
INCLUDES := $(ROOT)/include/linux.inc
VARIANT ?= scalar
ifeq ($(VARIANT),neon)
DEFINES := --defsym neon=1
else ifneq ($(VARIANT),scalar)
$(error select scalar or neon)
endif
vpath write_span.s ../../io
include $(ROOT)/common/program.mk
LIBRARY := addarrays
MODULES := $(OUT)/addarrays.o
include $(ROOT)/common/module.mk
.PHONY: variants consumer consumer-test
test-all: extra-neon
.PHONY: extra-neon
extra-neon:
ifeq ($(VARIANT),scalar)
	$(MAKE) VARIANT=neon test-all
endif
test smoke: check
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN)
variants: test-all
consumer: $(OUT)/addarrays
$(OUT)/addarrays: main.cpp $(OUT)/addarrays.a
	$(CROSS)g++ $(if $(filter neon,$(VARIANT)),-DUSE_NEON) -g -pipe -O2 -std=gnu++1z -Wall -Wextra -fPIC -no-pie $(if $(filter release,$(BUILD_MODE)),-s) -o $@ $^
consumer-test: consumer
	$(CROSS)readelf -hW $(OUT)/addarrays | grep -q 'Type:.*EXEC'
	python3 -BE -c 'import subprocess,sys; assert subprocess.check_output(sys.argv[1:], timeout=3) == b"2\t4\t6\t8\t10\t12\t14\t16\t\n"' $(QEMU) -L $(SYSROOT) $(OUT)/addarrays

KERNELS := gpr_addarrays scalar_addarrays fpu_addarrays sse_addarrays avx_addarrays avx2_addarrays avx512_addarrays generate_data avx2_addarrays_float
KERNEL_OBJ := $(addprefix $(OUT)/,$(addsuffix .o,$(KERNELS)))
all: $(OUT)/kernels.a $(OUT)/kernels.so
$(OUT)/kernels.a: $(KERNEL_OBJ)
	$(RM) $@
	$(CROSS)ar rcs $@ $^
$(OUT)/kernels.so: $(KERNEL_OBJ)
	$(CROSS)ld -shared -z text -z defs -z noexecstack -o $@ $^
.PHONY: kernels-check
check: kernels-check
kernels-check: $(OUT)/kernels.so $(OUT)/kernels.a
	$(CROSS)readelf -Wldr $< > $(OUT)/kernel-headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/kernel-headers
	! grep -Eq 'TEXTREL|NEEDED|R_AARCH64_' $(OUT)/kernel-headers
	test "$$($(CROSS)nm -D --defined-only $< | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "$(sort $(KERNELS))"
	$(CROSS)objdump -dr $(KERNEL_OBJ) >/dev/null
