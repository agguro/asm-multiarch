PROGRAM := pipedemo3
CONFIG ?= archive
INCLUDES := ../pipe.inc
ifeq ($(CONFIG),counted)
OPTIONS := --defsym counted=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or counted)
endif
CONFIGS := archive counted
include ../fork.mk
