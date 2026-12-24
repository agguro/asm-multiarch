LONG := fibrecursive
SHORT := fibrec
PROFILE_ARGS := 12
INCLUDES := ../recursive.inc
include ../timed.mk
.PHONY: boundary
$(OUT)/entry.o: main.s Makefile $(INCLUDES)
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax --fatal-warnings -I $(ROOT)/include $(MODE_FLAGS) $(DEFINES) --defsym check_entry=1 -o $@ $<
$(OUT)/entry: $(OUT)/entry.o $(OUT)/decimal.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
boundary: $(OUT)/entry
	python3 -BE -c 'import subprocess,sys; p=subprocess.run(sys.argv[1:]+["50"], capture_output=True, check=True, timeout=3); assert not p.stdout and not p.stderr' $(QEMU) -L $(SYSROOT) $<
test: boundary
