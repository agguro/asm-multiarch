ROOT := ../../..
PROGRAM := hello
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
VARIANT ?= redirect
ifeq ($(VARIANT),redirect)
REDIRECT := 1
else ifeq ($(VARIANT),copy)
REDIRECT := 0
else
$(error VARIANT must be redirect or copy)
endif
CONFIG := $(VARIANT)
SOURCES := hello.s
EXPECTED_NEEDED := libhello.so
include $(ROOT)/common/pie.mk
AS_OPTIONS += --defsym REDIRECT=$(REDIRECT) -al=$(@:.o=.lst)
PROGRAM_LIBS = -rpath '$$ORIGIN'
SO := $(DIR)/libhello.so
$(SO).1.0: $(DIR)/libhello.o
	$(LD) -shared -Bsymbolic -soname libhello.so -z noexecstack -z text -z defs -z relro -z now -o $@ $<
$(SO): $(SO).1.0
	ln -sfn $(notdir $<) $@
$(BIN): $(SO)
vpath pointer_probe.s $(ROOT)/tests/libraries
$(DIR)/probe: $(DIR)/pointer_probe.o $(SO)
	$(LD) $(LD_OPTIONS) -o $@ $^ $(PROGRAM_LIBS)
.PHONY: variants callgrind again
check: $(DIR)/probe
test smoke: check
	python3 $(ROOT)/tools/style.py libhello.s $(ROOT)/tests/libraries/pointer_probe.s
	@readelf -lW $(SO) | grep -q GNU_RELRO
	@! readelf -dW $(SO) | grep -Eq 'TEXTREL|NEEDED'
	@! readelf -rW $(BIN) | grep -q COPY
	timeout 3 $(DIR)/probe
	timeout 5 python3 -E $(ROOT)/tests/libraries/dynamic.py $(BIN)
variants:
	+$(MAKE) VARIANT=redirect test-all
	+$(MAKE) VARIANT=copy test-all
callgrind:
	+$(MAKE) MODE=debug check
	timeout 15 python3 -E $(ROOT)/tests/libraries/dynamic.py build/debug/$(VARIANT)/hello --callgrind
again:
	+$(MAKE) -B all
