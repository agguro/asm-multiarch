PROGRAM := hello-functions
SOURCES := main.s print.s write_span.s
GREETING := Hello world!
include ../greeting.mk
.PHONY: no-debug automake-test
no-debug: release
test-all: automake-test
automake-test:
	@mkdir -p build/automake
	cp configure.ac Makefile.am main.s $(ROOT)/lib/io/print.s $(ROOT)/lib/io/write_span.s $(ROOT)/include/linux.inc build/automake/
	cd build/automake && autoreconf -fi && ./configure
	$(MAKE) -C build/automake LOADER=$(LOADER) GAS=$(CROSS)as BINUTILS_LD=$(CROSS)ld STRIP=$(CROSS)strip no-debug
	python3 -BE $(ROOT)/tools/elf.py $(CROSS) $(LOADER) build/automake/hello
	$(TEST) build/automake/hello '$(GREETING)'
	$(TEST) build/automake/hello-stripped '$(GREETING)'
