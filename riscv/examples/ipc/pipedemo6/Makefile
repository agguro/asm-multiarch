PROGRAM := pipedemo6
CONFIG ?= archive
INCLUDES := ../pipe.inc $(CONFIG).inc
EXTRA = read_exact.s
ifeq ($(CONFIG),pipeline)
OPTIONS := --defsym pipeline=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or pipeline)
endif
CONFIGS := archive pipeline
include ../fork.mk
