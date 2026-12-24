INCLUDES := ../exec.inc
include ../fork.mk
$(OBJECTS): ../exec.mk
.PHONY: companion
all: companion
ifneq ($(HELPER_SOURCE),)
companion:
	+$(MAKE) -C $(HELPER_SOURCE) MODE=$(MODE) DIR=$(abspath $(DIR))/child $(HELPER_OPTIONS) check
	install -m755 $(DIR)/child/$(HELPER) $(DIR)/$(HELPER)
endif
