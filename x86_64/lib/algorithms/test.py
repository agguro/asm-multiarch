"""Construct a solved Latin grid with disjoint three-by-three boxes."""
import ctypes as c
import sys

solve = c.CDLL(sys.argv[1]).solve_sudoku
solve.argtypes = [c.POINTER(c.c_uint32)]
solution = [(row*3 + row//3 + col) % 9 + 1 for row in range(9) for col in range(9)]
for pos in range(81):
    for value in (0, solution[pos//9*9+(pos+1)%9], 10, 0xffffffff):
        cells = (c.c_uint32*83)(123, *solution, 456)
        cells[pos+1] = value
        before = list(cells)
        result = solve(c.cast(c.byref(cells, 4), c.POINTER(c.c_uint32)))
        assert result == int(value == 0)
        assert list(cells) == ([123, *solution, 456] if not value else before)
print(sys.argv[1], "324 guarded single-cell cases passed")
