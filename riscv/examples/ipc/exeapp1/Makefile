PROGRAM := exeapp1
HELPER_OBJECTS := main.o write_span.o
HELPER := hello
HELPER_SOURCE := ../hello
HELPER_CONFIG := default
CONFIG ?= archive
CONFIGS := archive named
ifeq ($(CONFIG),named)
OPTIONS := --defsym named=1
else ifneq ($(CONFIG),archive)
$(error select archive or named)
endif
include ../exec.mk
