ROOT := ../..
MODULE := libmodulo97
TEST_GROUP := validation
EXPORTS := modulo97.checkLength modulo97.parseNumber modulo97.calculate modulo97.check \
           Modulo97.CheckLength Modulo97.ParseNumber Modulo97.Calculate Modulo97.Check
MODULE_ASFLAGS = -al=$(DIR)/libmodulo97.lst
include $(ROOT)/common/pic_module.mk
PROBE := $(ROOT)/tests/validation/probe.s
$(DIR)/probe.so: $(PROBE) $(LIB) Makefile
	python3 $(ROOT)/tools/style.py $<
	$(AS) --64 --fatal-warnings --noexecstack -o $(DIR)/probe.o $<
	$(LD) -shared -z text -z defs -z noexecstack -o $@ $(DIR)/probe.o $(LIB)
test smoke: $(DIR)/probe.so
