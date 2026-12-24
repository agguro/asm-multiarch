PROGRAM := sigfpe
CONFIG ?= archive
ifeq ($(CONFIG),retry)
OPTIONS := --defsym retry=1
else ifneq ($(CONFIG),archive)
$(error CONFIG must be archive or retry)
endif
CONFIGS := archive retry
WAIT :=
EXTRA := install_signal.s
include ../fork.mk
