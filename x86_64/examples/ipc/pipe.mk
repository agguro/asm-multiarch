INCLUDES := ../pipe.inc
EXTRA = $(ROOT)/lib/io/read_exact.s $(SUPPORT)
include ../fork.mk
$(OBJECTS): ../pipe.mk
