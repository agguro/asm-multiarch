ROOT := ../../..
INCLUDES := $(ROOT)/include/linux.inc ../greeting.mk
vpath %.s $(ROOT)/lib/io $(ROOT)/lib/system
include $(ROOT)/common/program.mk
RUN_BIN := $(BIN)$(if $(filter release,$(BUILD_MODE)),.stripped)
TEST := python3 -BE ../greeting.py $(QEMU) $(SYSROOT)
all: $(RUN_BIN)
$(BIN).stripped: $(BIN)
	$(CROSS)strip -o $@ $<
.PHONY: test smoke test-all listing
listing: all
	$(CROSS)as -march=rv64gc -mabi=lp64d -fPIC -mno-relax $(DEFINES) --fatal-warnings -I $(ROOT)/include -al=$(OUT)/main.lst -o $(OUT)/listing.o main.s
test smoke: check $(RUN_BIN)
	$(TEST) $(RUN_BIN) '$(GREETING)' $(FAILURE)
test-all: greeting-modes
.PHONY: greeting-modes
greeting-modes:
	$(MAKE) BUILD_MODE=release test listing
	$(MAKE) BUILD_MODE=debug test
