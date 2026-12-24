ROOT := ../..
MODULE := qchar
EXPORTS := getunicode setunicode
include $(ROOT)/common/pic_module.mk

PROBE := $(ROOT)/tests/gui/qchar_probe.s
$(DIR)/probe.o: $(PROBE) Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
$(DIR)/probe: $(DIR)/probe.o $(LIB)
	$(LD) -pie --no-dynamic-linker -z noexecstack -z text -z defs -o $@ $^
.PHONY: probe
probe: $(DIR)/probe
	python3 $(ROOT)/tools/style.py $(PROBE)
	timeout 2 $<
test: probe
