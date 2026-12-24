ROOT := ../../..
PROGRAM := hello-functions
SOURCES := main.s $(ROOT)/lib/io/print.s $(ROOT)/lib/io/write_span.s
include $(ROOT)/common/pie.mk

.PHONY: no-debug automake-test
no-debug: release
test smoke: check
	timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py $(BIN) 'Hello world!'
automake-test: check
	@mkdir -p build/automake
	cp configure.ac Makefile.am $(SOURCES) build/automake/
	cd build/automake && autoreconf -fi && ./configure
	+$(MAKE) -C build/automake
	timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py build/automake/hello 'Hello world!'
	+$(MAKE) -C build/automake no-debug
	timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py build/automake/hello-stripped 'Hello world!'
