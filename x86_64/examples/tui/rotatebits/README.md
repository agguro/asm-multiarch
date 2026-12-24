# Two meanings of rotation

On Linux AMD64 build the GNU as / ld PIE with `make` and run
`build/release/subtree/rotatebits`. The subtree and staging example
shows the low six bits of 0xff64. Keep the sign and rotate the other
five bits left three or right two, each from the original. These
produce the same result because the counts sum to five. Uses signed_rotate,
u64tobin, print_stringz, strlen and write_span.

For the NASM/review demonstration run `make VARIANT=archive debug` and
`build/debug/archive/rotatebits`. The leading one of 10856 moves to
bit zero. The same rotate-through-carry sequence is already in the
Josephus module (rotateLeft with nlz_bisect, after Hacker's Delight).
Local RCL/ADC formatting emits all 64 bits through write_span.

`make variants` passed both native release and DWARF builds with
Python 3 string-slicing output checks and /dev/full write failures.
