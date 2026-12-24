ROOT := ../../..
PROGRAM := chaos_demo
MODE ?= $(if $(BUILD_MODE),$(BUILD_MODE),release)
PROVIDER ?= libchaos
SAVE ?= preserve
CONFIG := $(PROVIDER)-$(SAVE)
SOURCES := main.s demo.s $(ROOT)/lib/conversion/hex_legacy.s $(ROOT)/lib/io/write_span.s
BACKEND := $(ROOT)/lib/random/$(PROVIDER)
ifeq ($(PROVIDER),liblcg)
SOURCES += $(BACKEND)/liblcg.s
INCLUDES := $(BACKEND)/../seed.inc $(ROOT)/include/linux/time.inc
else ifeq ($(PROVIDER),libchaos)
EXPECTED_NEEDED := libchaos.so
else
$(error select libchaos or liblcg)
endif
include $(ROOT)/common/pie.mk
AS_OPTIONS += --defsym chaos_display=1 -I $(BACKEND) -al=$(@:.o=.lst)
ifeq ($(SAVE),volatile)
AS_OPTIONS += --defsym chaos_volatile=1
else ifneq ($(SAVE),preserve)
$(error select preserve or volatile)
endif
LIBOBJECTS := $(filter-out $(DIR)/main.o,$(OBJECTS))
ifeq ($(PROVIDER),libchaos)
$(DIR)/libchaos.o: $(BACKEND)/libchaos.s Makefile
	@mkdir -p $(@D)
	$(AS) $(AS_OPTIONS) -o $@ $<
$(DIR)/libchaos.so: $(DIR)/libchaos.o
	$(LD) -shared -soname libchaos.so -z text -z noexecstack -z defs -o $@ $<
$(BIN) $(DIR)/chaos_demo.so: $(DIR)/libchaos.so
PROGRAM_LIBS := -rpath '$$ORIGIN'
endif
all: $(DIR)/chaos_demo.a $(DIR)/chaos_demo.so
$(DIR)/chaos_demo.a: $(LIBOBJECTS)
	$(AR) rcs $@ $^
$(DIR)/chaos_demo.so: $(LIBOBJECTS)
	$(LD) -shared -z text -z noexecstack -z defs -o $@ $^ $(PROGRAM_LIBS)
$(DIR)/consumer: $(DIR)/main.o $(DIR)/chaos_demo.a $(if $(EXPECTED_NEEDED),$(DIR)/libchaos.so)
	$(LD) $(LD_OPTIONS) -o $@ $^ $(PROGRAM_LIBS)
.PHONY: variants
variants:
	+$(MAKE) PROVIDER=libchaos SAVE=preserve test-all
	+$(MAKE) PROVIDER=libchaos SAVE=volatile test-all
	+$(MAKE) PROVIDER=liblcg SAVE=preserve test-all
	+$(MAKE) PROVIDER=liblcg SAVE=volatile test-all
test smoke: check $(DIR)/consumer
	python3 test.py $(BIN)
