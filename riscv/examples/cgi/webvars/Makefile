PROGRAM := webvars
CLIENT := webvars.html
INCLUDES := ../table.inc
CONFIG ?= archive
override VARIANT := $(CONFIG)
MULTI_CONFIG := 1
ifeq ($(CONFIG),basics)
DEFINES = --defsym BASICS=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or basics)
endif
include ../common.mk
.PHONY: variants license
install: license
license:
	install -Dm644 LICENSE $(OUT)/site/LICENSE
variants: test-all
test-all:
	$(MAKE) CONFIG=archive selected-tests
	$(MAKE) CONFIG=basics selected-tests
$(OUT)/raw: $(OUT)/raw.o $(OBJECTS)
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -e raw_start -o $@ $^
test smoke: $(OUT)/raw
