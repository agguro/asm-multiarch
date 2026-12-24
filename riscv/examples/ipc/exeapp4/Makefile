PROGRAM := exeapp4
CONFIG ?= archive
CONFIGS := archive subtree
ifeq ($(CONFIG),subtree)
OPTIONS := --defsym subtree=1
else ifneq ($(CONFIG),archive)
$(error select archive or subtree)
endif
include ../exec.mk
companion: $(OUT)/browser-probe
	$(CROSS)readelf -Whldr $< >$(OUT)/probe.headers
	grep -q "FLAGS_1.*PIE" $(OUT)/probe.headers
	! grep -Eq "NEEDED|INTERP|TEXTREL|R_RISCV_" $(OUT)/probe.headers
$(OUT)/browser-probe: $(OUT)/probe.o $(OUT)/write_span.o
	$(CROSS)ld --no-relax -pie --no-dynamic-linker -z noexecstack -z text -z defs -o $@ $^
