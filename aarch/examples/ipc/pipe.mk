INCLUDES := ../pipe.inc
EXTRA = read_exact.s $(SUPPORT)
include ../fork.mk
$(OBJECTS): ../pipe.mk
