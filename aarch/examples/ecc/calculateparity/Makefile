PROGRAM := calculateparity
CONFIG ?= even
CONFIGS := even odd
ROUTINE := parity
ifeq ($(CONFIG),odd)
OPTIONS := --defsym odd=1
else ifneq ($(CONFIG),even)
$(error select even or odd)
endif
include ../common.mk
