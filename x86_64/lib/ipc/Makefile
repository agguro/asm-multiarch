MODULE := ipc
SOURCES := decimal_line.s install_signal.s ipc_key.s wait_child.s
EXPORTS := decimal_line install_signal ipc_key wait_child
PROBE := yes
include ../../common/support.mk
test:
	timeout 5 python3 -BE test.py $(LIB).so $(DIR)/probe
