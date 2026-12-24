PROGRAM := hello
SOURCES := main.s
ifeq ($(VARIANT),banana)
GREETING := Hello, World!
DEFINES := --defsym BANANA=1
FAILURE := 0
else
GREETING := Hello world!
endif
include ../greeting.mk
test-all:
	$(MAKE) VARIANT=banana greeting-modes
