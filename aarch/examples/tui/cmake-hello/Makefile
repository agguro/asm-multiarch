PROGRAM := cmake-hello
SOURCES := main.s
GREETING := Hello world
include ../greeting.mk
.PHONY: cmake-test
test-all: cmake-test
cmake-test:
	+@set -e; for mode in Debug Release; do \
	  d=build/cmake-$$mode; \
	  cmake -S . -B $$d -DCMAKE_BUILD_TYPE=$$mode -DLOADER=$(LOADER); \
	  cmake --build $$d; \
	  $(CROSS)readelf -dW $$d/hello | grep -q 'FLAGS_1.*PIE'; \
	  $(CROSS)readelf -lW $$d/hello | grep -q 'GNU_STACK.* RW '; \
	  $(CROSS)objdump -dr $$d/main.o >/dev/null; \
	  $(TEST) $$d/hello '$(GREETING)'; done
