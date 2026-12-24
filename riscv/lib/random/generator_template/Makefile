ROOT := ../../..
CONFIG ?= memory
VARIANT := $(CONFIG)
PROGRAM := probe
SOURCES := probe.s write_span.s
vpath write_span.s $(ROOT)/lib/io
INCLUDES := constant.inc ../seed.inc $(ROOT)/include/linux.inc
DEFINES = -al=$(@:.o=.lst) $(OPTIONS)
ifeq ($(CONFIG),immediate)
OPTIONS := --defsym immediate=1
else ifneq ($(CONFIG),memory)
$(error CONFIG must be memory or immediate)
endif
include $(ROOT)/common/program.mk
LIBRARY := generator_template
MODULES := $(OUT)/generator_template.o
include $(ROOT)/common/module.mk
$(OUT)/external.o: generator_template.s $(INCLUDES) Makefile
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax $(MODE_FLAGS) --fatal-warnings $(DEFINES) --defsym external_hook=1 -o $@ $<
$(OUT)/caller.o: probe.s $(INCLUDES) Makefile
	@mkdir -p $(@D)
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax $(MODE_FLAGS) --fatal-warnings -I $(ROOT)/include $(DEFINES) --defsym external_hook=1 -o $@ $<
$(OUT)/external.so: $(OUT)/external.o $(OUT)/hook.o
	$(CROSS)ld --no-relax -shared -z defs -z text -z noexecstack -o $@ $^
$(OUT)/external: $(OUT)/caller.o $(OUT)/write_span.o $(OUT)/external.so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -rpath '$$ORIGIN' -o $@ $(filter %.o,$^) -L$(OUT) -l:external.so
$(OUT)/dynamic: $(OBJECTS) $(OUT)/generator_template.so
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -rpath '$$ORIGIN' -o $@ $(OBJECTS) -L$(OUT) -l:generator_template.so
.PHONY: hook variants immediates
hook: $(OUT)/external
	$(CROSS)readelf -Wldr $< > $(OUT)/external.headers
	grep -q 'NEEDED.*external.so' $(OUT)/external.headers
	python3 -BE test.py $(QEMU) $(SYSROOT) $<
test smoke: check hook $(OUT)/dynamic
	python3 -BE test.py $(QEMU) $(SYSROOT) $(BIN) $(OUT)/dynamic
variants: test-all
ifeq ($(CONFIG),memory)
test-all: immediates
immediates:
	$(MAKE) CONFIG=immediate test-all
endif
