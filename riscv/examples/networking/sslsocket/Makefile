ROOT := ../../..
PROGRAM := bio_fixture
SOURCES := main.s local.s write_span.s fixture.s
vpath local.s $(ROOT)/lib/networking
vpath write_span.s $(ROOT)/lib/io
INCLUDES := $(ROOT)/include/linux.inc $(ROOT)/include/linux/file.inc $(ROOT)/include/networking/socket.inc
DEFINES = -al=$(@:.o=.lst)
include $(ROOT)/common/program.mk
TLS_OBJECTS := $(filter-out $(OUT)/fixture.o,$(OBJECTS))
$(OUT)/sslsocket: $(TLS_OBJECTS)
	$(CROSS)ld --no-relax -pie --dynamic-linker $(LOADER) -z noexecstack -z text -o $@ $^ -L$(SYSROOT)/lib -l:libssl.so.3 -l:libcrypto.so.3
.PHONY: system system-test test test-all
system: $(OUT)/sslsocket
	$(CROSS)readelf -Wldr $< > $(OUT)/headers
	grep -q 'NEEDED.*libssl.so.3' $(OUT)/headers
	grep -q 'NEEDED.*libcrypto.so.3' $(OUT)/headers
	! grep -q TEXTREL $(OUT)/headers
system-test: system
	timeout 25 python3 -BE test.py $(OUT)/sslsocket $(QEMU) $(SYSROOT)
test: check
	python3 -BE fixture_test.py $(BIN) $(QEMU) $(SYSROOT)
test-all:
	$(MAKE) BUILD_MODE=release test
	$(MAKE) BUILD_MODE=debug test
