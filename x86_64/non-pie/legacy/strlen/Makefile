AS = as
LD = ld
VARIANT ?= scalar
ifeq ($(VARIANT),scalar)
SIMD := 0
else ifeq ($(VARIANT),sse2)
SIMD := 1
else
$(error VARIANT must be scalar or sse2)
endif
DIR := build/$(VARIANT)
.PHONY: all test check smoke size disasm clean
all: $(DIR)/test
$(DIR)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) --32 -g --fatal-warnings --noexecstack --defsym USE_SSE2=$(SIMD) -o $@ $<
$(DIR)/test: $(DIR)/test.o $(DIR)/strlen.o
	$(LD) -m elf_i386 -no-pie -z noexecstack -o $@ $^
check: all
	python3 ../../../tools/style.py test.s strlen.s
	@readelf -h $(DIR)/test | grep 'Class:.*ELF32'
	@readelf -h $(DIR)/test | grep 'Machine:.*80386'
	@readelf -h $(DIR)/test | grep 'Type:.*EXEC'
	@readelf -lW $(DIR)/test | grep 'GNU_STACK.* RW '
	@objdump -dr $(DIR)/strlen.o $(DIR)/test.o >/dev/null
test smoke: check
	timeout 3 $(RUNNER) $(DIR)/test
size: all
	size $(DIR)/test
disasm: all
	objdump -dr $(DIR)/strlen.o
clean:
	$(RM) -r build
