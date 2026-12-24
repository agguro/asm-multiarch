ROOT := ../../..
SOURCES := main.s
INCLUDES := ../page.inc
include $(ROOT)/common/pie.mk
LD_OPTIONS = -pie --no-dynamic-linker -z noexecstack -z text -z defs
$(OBJECTS): ../smc.mk
test smoke: check
	timeout 5 python3 -B -E ../smc_test.py $(BIN)
