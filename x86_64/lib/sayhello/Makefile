ROOT := ../..
MODULE := sayhello
EXPORTS := sayhello
include $(ROOT)/common/pic_module.mk

# Original C++ consumer, optional and separate from the assembly builds.
HOST := ../../examples/tui/basics/QT/qtwidgetnasm
MOC ?= moc
UIC ?= uic
.PHONY: widget
widget: check
	@pkg-config --exists Qt5Widgets && command -v $(MOC) >/dev/null && command -v $(UIC) >/dev/null || \
	    { echo 'DEPENDENCY_MISSING: Qt5Widgets, moc and uic required' >&2; exit 1; }
	mkdir -p $(DIR)/widget
	$(UIC) $(HOST)/mainwindow.ui -o $(DIR)/widget/ui_mainwindow.h
	$(MOC) $(HOST)/mainwindow.h -o $(DIR)/widget/moc_mainwindow.cpp
	$(CXX) -std=c++11 -fPIC -no-pie $(if $(filter debug,$(MODE)),-g -O0,-O2) \
	    -DQT_DEPRECATED_WARNINGS -I$(DIR)/widget -I$(HOST) $$(pkg-config --cflags Qt5Widgets) \
	    $(HOST)/main.cpp $(HOST)/mainwindow.cpp $(DIR)/widget/moc_mainwindow.cpp \
	    $(LIB) $$(pkg-config --libs Qt5Widgets) -o $(DIR)/widget/qtwidgetnasm
	@readelf -hW $(DIR)/widget/qtwidgetnasm | grep -q 'Type:.*EXEC'
