PROGRAM := pipedemo4
CONFIG ?= vector
WAIT :=
SUPPORT = decimal_line.s
ifeq ($(CONFIG),separate)
OPTIONS := --defsym separate=1
else ifneq ($(CONFIG),vector)
$(error CONFIG must be vector or separate)
endif
CONFIGS := vector separate
include ../pipe.mk
