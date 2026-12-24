PROGRAM := x11info
EXTRA_LIBS := -l:libc.so.6
include ../xlib.mk
.PHONY: callgrind
callgrind:
	@test "$$(uname -m)" = aarch64 || { echo 'Callgrind requires native AArch64'; exit 1; }
	$(MAKE) CONFIG=system BUILD_MODE=debug check
	timeout 30 python3 -BE ../../../tests/gui/x11info.py build/debug/system/x11info --callgrind
