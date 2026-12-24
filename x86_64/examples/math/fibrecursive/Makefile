ROOT := ../../..
PROGRAM := fibrecursive
SHORT := fibrec
PROFILE_ARGS := 12
INCLUDES := ../recursive.inc
include ../timed.mk
.PHONY: boundary
boundary: debug
	timeout 8 gdb -nx -q -batch -ex 'break Fibonacci' -ex 'run 50' -ex 'print/d $$rax' --args build/debug/$(PROGRAM)/$(PROGRAM) | grep -Fx '$$1 = 50'
