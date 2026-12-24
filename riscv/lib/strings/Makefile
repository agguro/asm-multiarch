ROOT := ../..
PROGRAM := length_test
SOURCES := length_test.s
INCLUDES := $(ROOT)/include/linux.inc
include $(ROOT)/common/program.mk
MODULES := $(OUT)/strlen.o $(OUT)/strlen32.o $(OUT)/strlen_vector.o $(OUT)/palindrome.o
LIBRARY := length
include $(ROOT)/common/module.mk
test smoke: check
	$(RUN) -cpu rv64,v=false $(BIN)
	@status=0; $(RUN) -cpu rv64,v=false $(BIN) vector || status=$$?; test $$status = 77
	$(RUN) -cpu rv64,v=true,vlen=128,vext_spec=v1.0 $(BIN) vector
	$(RUN) -cpu rv64,v=true,vlen=256,vext_spec=v1.0 $(BIN) vector
CASE ?= all
CASE_NAMES := toupper toupper_gpr toupper_xmm toupper_ymm toupper_zmm tolower tolower_gpr tolower_xmm tolower_ymm tolower_zmm switchcase switchcase_gpr switchcase_xmm switchcase_ymm switchcase_zmm switchcase_branch
CASE_OBJ := $(addprefix $(OUT)/,$(addsuffix .o,$(CASE_NAMES)))
$(CASE_OBJ): $(ROOT)/include/macros/ascii_case.inc
vpath read_exact.s ../io
vpath write_span.s ../io
all: $(OUT)/case.a $(OUT)/case.so
$(OUT)/case.a: $(CASE_OBJ)
	$(CROSS)ar rcs $@ $^
$(OUT)/case.so: $(CASE_OBJ)
	$(CROSS)ld --no-relax -shared -z defs -z text -z noexecstack -o $@ $^
$(OUT)/case_probe: $(OUT)/case_probe.o $(OUT)/read_exact.o $(OUT)/write_span.o $(OUT)/case.a
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^
.PHONY: case-check case-test
case-check: $(OUT)/case.so $(OUT)/case_probe
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) $(OUT)/case_probe
	$(CROSS)readelf -Wldr $< >$(OUT)/case.headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/case.headers
	! grep -Eq 'TEXTREL|NEEDED|R_RISCV_' $(OUT)/case.headers
	test "$$($(CROSS)nm -D --defined-only $< | awk '{print $$3}' | LC_ALL=C sort | xargs)" = "$(sort $(CASE_NAMES))"
case-test: case-check
	python3 -BE case_test.py $(QEMU) $(SYSROOT) $(OUT)/case_probe $(CASE)
check: case-check
test: case-test
