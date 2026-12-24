ROOT := ../../..
PROGRAM := libexample
BINDING ?= default
ifeq ($(BINDING),symbolic)
BIND_FLAGS := -Bsymbolic
else ifneq ($(BINDING),default)
$(error BINDING must be default or symbolic)
endif
CONFIG := $(BINDING)
SOURCES := main.s
EXPECTED_NEEDED := libc.so.6 libshared.so
include $(ROOT)/common/pie.mk
AR = ar
AS_OPTIONS += -al=$(@:.o=.lst)
PROGRAM_LIBS = -l:libc.so.6 -rpath '$$ORIGIN'
vpath static.s $(ROOT)/lib/static
vpath shared.s $(ROOT)/lib/shared
$(DIR)/libstatic.a: $(DIR)/static.o
	$(AR) rcs $@ $<
$(DIR)/libshared.so: $(DIR)/shared.o
	$(LD) -shared -soname libshared.so $(BIND_FLAGS) -z noexecstack -z text -z defs -o $@ $< -l:libglib-2.0.so.0 -l:libc.so.6
$(BIN): $(DIR)/libstatic.a $(DIR)/libshared.so

.PHONY: variants
test smoke: check
	python3 $(ROOT)/tools/style.py $(ROOT)/lib/static/static.s $(ROOT)/lib/shared/shared.s
	@readelf -dW $(BIN) | grep -Fq '[$$ORIGIN]'
	@readelf -rW $(BIN) | grep -q versionstring1
	@! readelf -rW $(BIN) | grep -q COPY
	timeout 5 python3 -E $(ROOT)/tests/libraries/libexample.py $(BIN)
variants:
	+$(MAKE) BINDING=default test-all
	+$(MAKE) BINDING=symbolic test-all
