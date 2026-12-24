ROOT := ../../..
PROGRAM := hello
AR = ar
SOURCES := hello.s
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
include $(ROOT)/common/pie.mk
LD_OPTIONS := -pie --no-dynamic-linker -z text -z defs -z noexecstack
AS_OPTIONS += -al=$(@:.o=.lst)
LIB := $(DIR)/libhello$(if $(filter debug,$(MODE)),-dev).a
$(LIB): $(DIR)/libhello.o
	$(AR) rcs $@ $<
$(BIN): $(LIB)
check: archive-check
.PHONY: archive-check callgrind
archive-check: all
	python3 $(ROOT)/tools/style.py libhello.s
	@test "$$(nm -g --defined-only $(LIB) | awk '/ T / {print $$3}' | LC_ALL=C sort | xargs)" = 'Exit WriteString'
	@! readelf -lW $(BIN) | grep -q INTERP
	@objdump -dr $(LIB) >/dev/null
test smoke: check
	timeout 5 python3 -E $(ROOT)/tests/libraries/hello.py $(BIN)
callgrind:
	+$(MAKE) MODE=debug check
	timeout 15 python3 -E $(ROOT)/tests/libraries/hello.py build/debug/hello --callgrind
