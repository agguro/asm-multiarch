INCLUDES := ../exec.inc ../exec.mk
include ../fork.mk
.PHONY: companion
all check: companion
ifneq ($(HELPER_SOURCE),)
companion:
	$(MAKE) -C $(HELPER_SOURCE) BUILD_MODE=$(BUILD_MODE) CONFIG=$(HELPER_CONFIG) OUT=$(abspath $(OUT))/child check
	$(CROSS)ld --no-relax -pie --no-dynamic-linker -z noexecstack -z text -z defs -o $(OUT)/$(HELPER) $(addprefix $(OUT)/child/,$(HELPER_OBJECTS))
	$(CROSS)readelf -Whldr $(OUT)/$(HELPER) >$(OUT)/child/headers
	grep -q "FLAGS_1.*PIE" $(OUT)/child/headers
	! grep -Eq "NEEDED|INTERP|TEXTREL|R_RISCV_" $(OUT)/child/headers
endif
