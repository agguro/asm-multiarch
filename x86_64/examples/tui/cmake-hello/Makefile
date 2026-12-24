ROOT := ../../..
PROGRAM := cmake-hello
SOURCES := main.s
include $(ROOT)/common/pie.mk

.PHONY: cmake-test
test smoke: check
	timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py $(BIN) 'Hello world'
cmake-test: check
	@set -e; for mode in Debug Release; do \
	  d=build/cmake-$$mode; \
	  cmake -S . -B $$d -DCMAKE_BUILD_TYPE=$$mode -DLOADER=$(LOADER); \
	  cmake --build $$d; \
	  readelf -dW $$d/hello | grep -q 'FLAGS_1.*PIE'; \
	  readelf -lW $$d/hello | grep -q 'GNU_STACK.* RW '; \
	  objdump -dr $$d/main.o >/dev/null; \
	  timeout 5 python3 -E $(ROOT)/tests/tui/greeting.py $$d/hello 'Hello world'; done
