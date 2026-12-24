# Include after program.mk. MODULES lists local objects for both libraries.
$(MODULES): $(ROOT)/common/module.mk
$(BIN): $(OUT)/$(LIBRARY).a
$(OUT)/$(LIBRARY).a: $(MODULES)
	$(CROSS)ar rcs $@ $^
$(OUT)/$(LIBRARY).so: $(MODULES)
	$(CROSS)ld --no-relax -shared -Bsymbolic-functions -z defs -z text -z noexecstack -o $@ $^
all: $(OUT)/$(LIBRARY).so
.PHONY: test test-all smoke module-check
module-check: $(OUT)/$(LIBRARY).so
	$(CROSS)readelf -Wldr $< > $(OUT)/headers
	grep -q 'GNU_STACK.* RW ' $(OUT)/headers
	! grep -Eq 'TEXTREL|NEEDED|R_RISCV_' $(OUT)/headers
	$(CROSS)nm -D --defined-only $<
check: module-check
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
