# Sudoku solver

`make test-all` builds sudoku.a and sudoku.so in release and debug
directories. [solve_sudoku](sudoku.s) takes a writable array of 81
row-major dwords in RDI. Each value is 1 through 9 or zero for a blank.
It returns 1 in EAX after writing the first solution, or zero with the
input unchanged if clues conflict or the puzzle is unsatisfiable. It
clobbers SysV volatile registers and flags and needs no external symbols.

The local tests remove each cell of a valid grid and inject a conflicting
or out-of-range value at each position. The
[example](../../examples/algorithms/sudoku_solver/README.md) also tests
backtracking, impossible inputs and the display format.
