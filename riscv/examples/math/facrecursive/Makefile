LONG := facrecursive
SHORT := facrec
PROFILE_ARGS := 12
INCLUDES := ../recursive.inc
include ../timed.mk
.PHONY: probe
probe:
	$(MAKE) -C $(ROOT)/lib/math BUILD_MODE=debug decimal-test
