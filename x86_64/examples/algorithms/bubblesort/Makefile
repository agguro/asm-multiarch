AS = as
LD = ld
OPTIMIZE_STEP ?= 0
DATA ?= mixed
BUILD_MODE ?= release
LOADER ?= /lib64/ld-linux-x86-64.so.2

ifneq ($(filter 0 1 2,$(OPTIMIZE_STEP)),$(OPTIMIZE_STEP))
$(error OPTIMIZE_STEP must be 0, 1 or 2)
endif
ifeq ($(filter mixed descending,$(DATA)),)
$(error DATA must be mixed or descending)
endif
ifeq ($(filter debug release,$(BUILD_MODE)),)
$(error BUILD_MODE must be debug or release)
endif
ifneq ($(words $(OPTIMIZE_STEP) $(DATA) $(BUILD_MODE)),3)
$(error Select one step, dataset and mode)
endif

DIR := build/$(BUILD_MODE)/$(DATA)/step$(OPTIMIZE_STEP)
BIN := $(DIR)/bubblesort
FLAGS := --64 --fatal-warnings --noexecstack --defsym STEP=$(OPTIMIZE_STEP) \
         --defsym DESCENDING=$(if $(filter descending,$(DATA)),1,0) \
         $(if $(filter debug,$(BUILD_MODE)),-g)
LINK := -z noexecstack -z text -z defs
.PHONY: all optimize0 optimize1 optimize2 debug release check test smoke disasm size clean profile
.DELETE_ON_ERROR:
all: $(BIN)
optimize0 optimize1 optimize2:
	+$(MAKE) OPTIMIZE_STEP=$(subst optimize,,$@) all
debug release:
	+$(MAKE) BUILD_MODE=$@ all
$(DIR)/%.o: %.s Makefile
	@mkdir -p $(@D)
	$(AS) $(FLAGS) -o $@ $<
$(BIN): $(DIR)/bubblesort.o $(DIR)/sort.o
	$(LD) $(LINK) -pie --dynamic-linker $(LOADER) -o $@ $^
$(DIR)/probe.so: $(DIR)/probe.o $(DIR)/sort.o
	$(LD) $(LINK) -shared -Bsymbolic -o $@ $^
check: $(BIN) $(DIR)/probe.so
	python3 ../../../tools/style.py bubblesort.s sort.s probe.s
	@readelf -hW $(BIN) | grep -q 'Class:.*ELF64'
	@readelf -hW $(BIN) | grep -q 'Machine:.*X86-64'
	@readelf -dW $(BIN) | grep -q 'FLAGS_1.*PIE'
	@readelf -lW $(BIN) | grep -q 'GNU_STACK.* RW '
	@! readelf -dW $(BIN) | grep -Eq 'TEXTREL|NEEDED'
	@nm $(BIN) | grep -q ' T bubble_sort$$'
	@readelf -rW $(DIR)/sort.o $(DIR)/bubblesort.o >/dev/null
	@objdump -dr $(DIR)/sort.o $(DIR)/bubblesort.o $(DIR)/probe.o >/dev/null
smoke: check
	timeout 3 $(BIN) | grep 'Number of swaps'
test: check
	python3 -E test.py $(DIR) $(OPTIMIZE_STEP) $(DATA)
disasm: all
	objdump -dr $(BIN)
size: all
	size $(BIN)
profile: debug
	timeout 15 valgrind --tool=callgrind --dump-instr=yes --collect-jumps=yes \
	 --callgrind-out-file=build/callgrind.$(DATA).$(OPTIMIZE_STEP) build/debug/$(DATA)/step$(OPTIMIZE_STEP)/bubblesort
clean:
	$(RM) -r build

.PHONY: test-all
test-all:
	@set -e; for mode in release debug; do for data in mixed descending; do \
	  for step in 0 1 2 0; do \
	    $(MAKE) --no-print-directory BUILD_MODE=$$mode DATA=$$data OPTIMIZE_STEP=$$step test; \
	  done; done; done
