MODULE := sudoku
SOURCES := sudoku.s
EXPORTS := solve_sudoku
include ../../common/support.mk
test:
	timeout 5 python3 -BE test.py $(LIB).so
