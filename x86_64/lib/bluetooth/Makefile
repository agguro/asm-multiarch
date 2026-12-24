MODULE := address
SOURCES := address.s
EXPORTS := format_bdaddr parse_bdaddr
include ../../common/support.mk
test:
	timeout 5 python3 -BE test.py $(LIB).so
