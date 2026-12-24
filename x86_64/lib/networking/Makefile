ROOT := ../..
MODULE := ipv4
EXPORTS := IP2Hex htond ntohd ipv4_parse ipv4_reverse
TEST_GROUP := networking
include $(ROOT)/common/pic_module.mk

# Keep the address parser independent of socket code.
.PHONY: local-all local-check local-test
all: local-all
check: local-check
test: local-test
local-all:
	+$(MAKE) -f local.mk MODE=$(MODE) all
local-check: local-all
	+$(MAKE) -f local.mk MODE=$(MODE) check
local-test: local-check
	+$(MAKE) -f local.mk MODE=$(MODE) test
