# Sudoku library

[solve_sudoku](sudoku.s) takes a writable array of 81 aligned 32-bit cells
in x0 in row order. Zero means blank. Other cells must be 1 through 9.
The Armv8-A AAPCS64 function returns 1 in w0 after filling the first
solution or 0 with all cells restored for conflicting or impossible clues.
Volatile registers and flags may change. It needs no external symbols.

The [archive](../../../nasm-archive/projects/sudoku_solver/sudoku_solver.asm)
tries digits in ascending order. The [x86_64 library](../../../x86_64/lib/algorithms/README.md)
also validates existing clues. Each trial checks a row, column and box.
Failed guesses unwind with the blank restored. Allow a 16-byte entry
frame and 32 bytes per active blank. Bound execution for hard puzzles.

Use [the cross tools](../../README.md) with `make` for sudoku.a and sudoku.so
under build/release/default. Run `make check`, `make test-all` or `make clean`.
Python 3.10+ feeds a temporary file to the archive-linked probe. Both
QEMU user modes passed 324 single-cell checks and eight board cases,
including rollback and the [shared fixture](../../../x86_64/tests/vectors/sudoku.json).
