# Terminal dimensions

On Linux AMD64 run `make` then `build/release/subtree/winsize` in a
terminal. The program queries stdout, not stdin. It returns 1 for a
pipe or failed request instead of reporting invented zero dimensions.

The subtree and consolidated approach calls print_stringz (using strlen)
and u64toa. With `make VARIANT=archive debug`, run
`build/debug/archive/winsize` for the NASM/review fixed-width labels,
16-bit division and backward STOSB. Test the entire quotient, not AL:
2560 divided by ten yields 256, whose low byte is zero. Clear DF before
calling write_span. Both variants read four adjacent unsigned shorts.

`make variants` passed native release and DWARF tests using GNU as,
ld and Python 3. Three private pseudo-terminal fixtures check exact
labels and decimal bytes including 0, 2560 and 65535. A pipe tests
failure without output; the caller's terminal is not changed.
