# Recursive Sudoku demonstration

The [NASM DWARF example](../../../../nasm-archive/projects/sudoku_solver/sudoku_solver.asm)
and its review and staging ports search row by row with ascending digits.
The [x86_64 implementation](../../../../x86_64/examples/algorithms/sudoku_solver/README.md)
adds validation and buffered output. This Armv8-A program uses the
[AAPCS64 solver](../../../lib/algorithms/README.md) and
[write_span](../../../lib/io/README.md) without a C runtime.

From this directory use [the cross tools](../../../README.md).

```sh
make -j4
qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/sudoku_solver
make check smoke size disasm
make test-all
make -C ../../../lib/algorithms test-all
make clean
```

The program prints the original board, then a solution starting with
2 9 7 4 6 1 8 5 3. Exit codes are 0 for solved, 1 for unsolved and 2 for
a returned write error. Release and debug QEMU user tests matched all
1,535 bytes against the shared puzzle and answer and returned 2 with
a read-only stdout descriptor. Library tests cover unsolvable boards.
