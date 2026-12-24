AS = as
LD = ld
.PHONY: all test clean
all: build/fetch-display
build/fetch-display.o: fetch-display.s
	@mkdir -p build
	$(AS) --64 -o $@ $<
build/fetch-display: build/fetch-display.o
	$(LD) -o $@ $<
test: all
	python3 test_native.py
clean:
	rm -rf build
