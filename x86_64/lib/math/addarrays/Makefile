ROOT := ../../..
MODULE := addarrays
EXPORTS := AddArrays
TEST_GROUP := math
include $(ROOT)/common/pic_module.mk
.PHONY: consumer consumer-test
consumer: $(DIR)/addarrays
$(DIR)/addarrays: main.cpp $(LIB)
	$(CXX) -g -pipe -O2 -std=gnu++1z -Wall -Wextra -fPIC -no-pie $(if $(filter release,$(MODE)),-s) -o $@ $^
consumer-test: consumer
	@readelf -hW $(DIR)/addarrays | grep -q 'Type:.*EXEC'
	grep -qw avx /proc/cpuinfo
	timeout 3 python3 -E -c 'import subprocess; assert subprocess.check_output(["$(DIR)/addarrays"]) == b"2\t4\t6\t8\t10\t12\t14\t16\t\n"'

# Keep the original aligned eight-float ABI separate from the other kernels.
KERNELS := avx2_addarrays avx2_addarrays_float avx512_addarrays avx_addarrays \
           fpu_addarrays generate_data gpr_addarrays scalar_addarrays sse_addarrays
KERNEL_OBJ := $(addprefix $(DIR)/,$(addsuffix .o,$(KERNELS)))
all: $(DIR)/kernels.a $(DIR)/kernels.so
$(KERNEL_OBJ): $(DIR)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack $(if $(filter debug,$(MODE)),-g) -o $@ $<
$(DIR)/kernels.a: $(KERNEL_OBJ)
	$(RM) $@
	$(AR) rcs $@ $^
$(DIR)/kernels.so: $(KERNEL_OBJ)
	$(LD) -shared -z text -z defs -z noexecstack -o $@ $^
.PHONY: kernels-check kernels-test
check: kernels-check
kernels-check: $(DIR)/kernels.so
	python3 -BE $(ROOT)/tools/style.py $(addsuffix .s,$(KERNELS))
	@readelf -lW $< | grep -q 'GNU_STACK.* RW '
	@! readelf -dW $< | grep -Eq 'TEXTREL|NEEDED'
	@test "$$(nm -D --defined-only $< | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "$(sort $(KERNELS))"
	@objdump -dr $(KERNEL_OBJ) >/dev/null
test: kernels-test
kernels-test: kernels-check
	timeout 6 python3 -BE kernels.py $(DIR)/kernels.so
