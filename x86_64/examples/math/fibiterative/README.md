# Iterative Fibonacci

Build this Linux AMD64 PIE with GNU as and ld using `make`. Run
`build/release/fibiterative/fibiterative` with no arguments. The archive,
Math/Fibonacci/Iterative, GNU-as review and staging versions print
“Fibonacci numbers (iteration)”. Use `make PROGRAM=fibonacci` for the
fibonacciiteratively sibling's “Fibonaccinumbers” heading.

Agguro's 2013 loop exchanges the previous and current 128-bit register
pairs, adds the low halves and propagates carry into the high halves.
The final carry stops the loop before a wrapped result reaches stdout.
Starting with F(−1) = 1 and F(0) = 0 lets the same loop print both
initial values. It prints 187 rows from F(0) to F(186). Every value uses
[variable-width four-limb conversion](../decimal.s), including the final
39-digit result. The count includes the two seed rows.

[Elapsed CLOCK_REALTIME](../timed.inc) includes printing the rows. When
the fractional difference is negative, borrowing a second adds a billion
nanoseconds. The old negation gave an incorrect fraction. Exit status
is zero on success or one on a clock or output error.

`make variants` runs ELF, style and Python checks on both names in release
and DWARF builds with listings. It compares all rows with arbitrary-precision
integers and checks failed output on /dev/full. `make borrow` injects
timestamps in GDB. `make callgrind` profiles the loop with Valgrind.
`make clean` removes local build files.
