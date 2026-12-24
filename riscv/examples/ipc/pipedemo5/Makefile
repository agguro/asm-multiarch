PROGRAM := pipedemo5
CONFIG ?= archive
ifeq ($(CONFIG),quoted)
OPTIONS := --defsym quoted=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or quoted)
endif
CONFIGS := archive quoted
include ../pipe.mk
