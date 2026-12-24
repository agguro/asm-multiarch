ROOT := ../../..
MODULE := generator_template
EXPORTS := init_entropy get_random_int32 get_random_int64 get_random_float32 get_random_float64 _do_math
TEST_GROUP := random
CONFIG ?= memory
MODULE_ASFLAGS = -I $(ROOT)/include -al=$(@:.o=.lst)
ifeq ($(CONFIG),immediate)
MODULE_ASFLAGS += --defsym immediate=1
else ifneq ($(CONFIG),memory)
$(error CONFIG must be memory or immediate)
endif
include $(ROOT)/common/pic_module.mk
DEPS := constant.inc ../seed.inc $(ROOT)/include/linux/time.inc
$(OBJ): $(DEPS)
.PHONY: variants hook
variants:
	+$(MAKE) CONFIG=memory test-all
	+$(MAKE) CONFIG=immediate test-all
$(DIR)/external.o: generator_template.s $(DEPS) Makefile
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack $(MODULE_ASFLAGS) --defsym external_hook=1 -o $@ $<
$(DIR)/hook.o: $(ROOT)/tests/random/hook.s
	@mkdir -p $(@D)
	$(AS) --64 --fatal-warnings --noexecstack -o $@ $<
$(DIR)/external.so: $(DIR)/external.o $(DIR)/hook.o
	$(LD) -shared -z defs -z text -z noexecstack -o $@ $^
hook: $(DIR)/external.so
	python3 $(ROOT)/tools/style.py $(DEPS) $(ROOT)/tests/random/hook.s
	timeout 5 python3 -E $(ROOT)/tests/random/generator_template.py $<
test smoke: hook
