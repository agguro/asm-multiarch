# Recursive Sudoku solver

Run make and ./build/release/sudoku_solver to display the original puzzle
and solved board. The first solved row reads 2 9 7 4 6 1 8 5 3. No input
or external libraries required. Exit 0 on success, 1 for no solution,
2 for a returned write error. Output uses [write_span](../../../lib/io/write_span.s).

[solve_sudoku](../../../lib/algorithms/sudoku.s) takes a writable array
of 81 row-major 32-bit cells in RDI. Zero means blank, 1..9 are clues.
The first solution replaces the grid and returns EAX=1. Invalid inputs
and unsatisfiable boards return EAX=0 with all cells restored. Caller-saved
registers and flags are volatile. Up to 81 recursive trial frames; runtime
depends on search complexity. Use a timeout for untrusted puzzles.

The single NASM elf64 DWARF recipe, review and staged copies use row-major
recursive backtracking and ascending candidates. The new implementation
checks initial clues even on full boards, merges the three safety scans
into one private predicate and renders a whole board before writing.
The native release and DWARF output matched the independently assembled
original byte-for-byte (1,535 bytes). GDB confirmed stack alignment.

Use make check, make test, make test-all, make smoke, make debug,
make release, make size, make disasm or make clean. Both builds passed
the [portable fixture](../../../tests/vectors/sudoku.json), exact stdout,
a failed write and eight grid checks including empty, contradictory,
out-of-range and unsatisfiable inputs, rollback and boundary canaries.
