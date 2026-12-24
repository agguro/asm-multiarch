LIBRARY := sayhello
include ../qt.mk

# The optional original C++ consumer is separate from the assembly builds.
HOST := ../../../x86_64/examples/tui/basics/QT/qtwidgetnasm
MOC ?= moc
UIC ?= uic
TARGET_CXX ?= $(CROSS)g++
QT_PKG = PKG_CONFIG_PATH= PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) PKG_CONFIG_LIBDIR=$(SYSROOT)/lib/pkgconfig:$(SYSROOT)/usr/lib/aarch64-linux-gnu/pkgconfig pkg-config
.PHONY: widget
widget: check
	@$(QT_PKG) --exists Qt5Widgets && command -v $(MOC) >/dev/null && command -v $(UIC) >/dev/null && command -v $(TARGET_CXX) >/dev/null || \
	    { echo 'DEPENDENCY_MISSING: target Qt5Widgets and C++ driver, host moc and uic required' >&2; exit 1; }
	mkdir -p $(OUT)/widget
	$(UIC) $(HOST)/mainwindow.ui -o $(OUT)/widget/ui_mainwindow.h
	$(MOC) $(HOST)/mainwindow.h -o $(OUT)/widget/moc_mainwindow.cpp
	$(TARGET_CXX) -std=c++11 -fPIC -no-pie $(if $(filter debug,$(BUILD_MODE)),-g -O0,-O2) \
	    -DQT_DEPRECATED_WARNINGS -I$(OUT)/widget -I$(HOST) $$($(QT_PKG) --cflags Qt5Widgets) \
	    $(HOST)/main.cpp $(HOST)/mainwindow.cpp $(OUT)/widget/moc_mainwindow.cpp \
	    $(OUT)/sayhello.a $$($(QT_PKG) --libs Qt5Widgets) -o $(OUT)/widget/qtwidgetnasm
	$(CROSS)readelf -hW $(OUT)/widget/qtwidgetnasm | grep -q 'Machine:.*AArch64'
	$(CROSS)readelf -hW $(OUT)/widget/qtwidgetnasm | grep -q 'Type:.*EXEC'
