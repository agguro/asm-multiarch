PROGRAM := mysqlversion
SUPPORT = $(ROOT)/lib/system/start_main.s
HEADERS := ../version.inc
FIXTURE_SOURCE := ../version_fixture.s
TEST_SCRIPT := ../version_test.py
FIXED_LAYOUT := $(if $(filter runtime,$(or $(CONFIG),runtime)),no,yes)
include ../mysql.mk
ifeq ($(FIXED_LAYOUT),yes)
LD_OPTIONS = -no-pie --dynamic-linker $(LOADER) -z noexecstack -z defs
endif
