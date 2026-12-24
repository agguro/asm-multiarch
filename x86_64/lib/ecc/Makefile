MODULE := ecc
SOURCES := parity.s checkparity.s hamming.s
EXPORTS := parity parity64 checkparity checkparitybit checkparity63 hamming84
include ../../common/support.mk
test:
	timeout 6 python3 -BE test.py $(LIB).so
