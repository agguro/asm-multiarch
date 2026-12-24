PROGRAM := exeapp4
CONFIG ?= archive
include ../exec.mk
ifeq ($(CONFIG),subtree)
AS_OPTIONS += --defsym subtree=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or subtree)
endif
companion: $(DIR)/browser-probe
$(DIR)/browser-probe: $(DIR)/probe.o $(DIR)/write_span.o
	$(LD) $(LD_OPTIONS) -o $@ $^
	python3 $(ROOT)/tools/style.py probe.s
	@readelf -dW $@ | grep -q 'FLAGS_1.*PIE'
	@! readelf -dW $@ | grep -Eq 'TEXTREL|NEEDED'
.PHONY: variants
variants:
	+$(MAKE) CONFIG=archive test-all
	+$(MAKE) CONFIG=subtree test-all
