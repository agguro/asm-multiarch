SOURCES := main.s mainwindow.s
PROGRAM := gtk3-window
EXTRA_LIBS := libgio-2.0.so.0
include ../../../common/gtk_window.mk
AUTO := build/automake/$(BUILD_MODE)
PKG_DIRS := $(SYSROOT)/lib/pkgconfig:$(SYSROOT)/usr/lib/riscv64-linux-gnu/pkgconfig:$(SYSROOT)/usr/share/pkgconfig
CONFIG_ENV = PKG_CONFIG_PATH= PKG_CONFIG_LIBDIR=$(PKG_DIRS) PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) GAS=$(CROSS)as BINUTILS_LD=$(CROSS)ld STRIP=$(CROSS)strip
.PHONY: no-debug automake-test automake-objects
no-debug: release
$(AUTO)/src/configure: configure.ac Makefile.am main.s mainwindow.s
	mkdir -p $(@D)
	cp $^ $(@D)/
	cd $(@D) && autoreconf -fi
automake-objects: $(AUTO)/src/configure
	mkdir -p $(AUTO)/objects
	cd $(AUTO)/objects && $(CONFIG_ENV) ../src/configure -q --enable-objects-only
	$(MAKE) -C $(AUTO)/objects
	$(CROSS)ld --no-relax -r -o $(AUTO)/combined.o $(AUTO)/objects/main.o $(AUTO)/objects/mainwindow.o
	$(CROSS)nm $(AUTO)/combined.o | grep ' T mainWindow$$'
automake-test: $(AUTO)/src/configure
	mkdir -p $(AUTO)/out
	cd $(AUTO)/out && $(CONFIG_ENV) ../src/configure -q
	$(MAKE) -C $(AUTO)/out SYSROOT=$(SYSROOT) LOADER=$(LOADER) no-debug
	@set -e; for bin in $(AUTO)/out/window $(AUTO)/out/window-stripped; do \
	    $(CROSS)readelf -dW $$bin | grep -q 'FLAGS_1.*PIE'; \
	    $(CROSS)readelf -lW $$bin | grep -q 'GNU_STACK.* RW '; \
	    $(CROSS)objdump -dr $$bin >/dev/null; \
	    timeout 60 python3 -BE $(ROOT)/tests/gui/window.py $$bin $(QEMU) $(SYSROOT); \
	done
check: compare-objects
.PHONY: compare-objects
compare-objects: automake-objects $(OBJECTS)
	@set -e; for name in main mainwindow; do \
	    $(CROSS)objcopy -O binary -j .text $(OUT)/$$name.o $(OUT)/$$name.bin; \
	    $(CROSS)objcopy -O binary -j .text $(AUTO)/objects/$$name.o $(AUTO)/$$name.bin; \
	    cmp $(OUT)/$$name.bin $(AUTO)/$$name.bin; \
	done
