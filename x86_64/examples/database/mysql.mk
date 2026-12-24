ROOT := ../../..
CONFIG ?= runtime
SOURCES := main.s $(SUPPORT)
INCLUDES := ../mysql.inc $(HEADERS)
PROGRAM_LIBS := -l:libc.so.6
EXPECTED_NEEDED := libc.so.6
include $(ROOT)/common/pie.mk
$(OBJECTS): ../mysql.mk
FIXTURE := $(DIR)/fixture/libmysqlclient.so
ifeq ($(CONFIG),direct)
AS_OPTIONS += --defsym direct=1
$(BIN): $(FIXTURE)
PROGRAM_LIBS += -L$(DIR)/fixture -lmysqlclient
EXPECTED_NEEDED += libmysqlclient.so
else ifeq ($(CONFIG),system)
AS_OPTIONS += --defsym direct=1
PROGRAM_LIBS += -lmysqlclient
EXPECTED_NEEDED += $(CLIENT_SONAME)
test smoke:
	@echo "Use CONFIG=runtime or CONFIG=direct for isolated tests" >&2
	@exit 1
else ifneq ($(CONFIG),runtime)
$(error CONFIG must be runtime, direct or system)
endif
$(FIXTURE): $(FIXTURE_SOURCE) Makefile ../mysql.mk
	@mkdir -p $(@D)
	$(AS) $(AS_OPTIONS) -o $(@D)/fixture.o $<
	$(LD) -shared -z text -z defs -z noexecstack -soname libmysqlclient.so -o $@ $(@D)/fixture.o $(FIXTURE_LIBS)
	python3 $(ROOT)/tools/style.py $<
$(DIR)/missing/libmysqlclient.so:
	@mkdir -p $(@D)
	$(LD) -shared -z noexecstack -o $@ -b binary /dev/null
.PHONY: variants
variants:
	+$(MAKE) CONFIG=runtime test-all
	+$(MAKE) CONFIG=direct test-all
ifneq ($(CONFIG),system)
test smoke: check $(FIXTURE) $(DIR)/missing/libmysqlclient.so
	timeout 6 python3 -B -E $(TEST_SCRIPT) $(BIN)
endif
