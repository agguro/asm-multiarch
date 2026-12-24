# Reconstruct a quadratic equation

This Linux AMD64 CGI receives three integer fields via POST. The field
`d` is a signed square root of the discriminant. The original
[HTML client](../../../../nasm-archive/projects/quadraticequations/index.html)
uses jQuery on localhost. No server, browser or installation is required
to try the assembly backend locally.

```sh
make
body='d=3&x1=2&x2=-2'
printf %s "$body" | env -i REQUEST_METHOD=POST CONTENT_LENGTH=${#body} build/release/quadraticequations
```

The historical text/html header precedes JSON with string fields d, x1,
x2 and equation. For these inputs the two equations are 3x²/4−3=0 and
−3x²/4+3=0, separated by HTML breaks. Both give D=9.

## Algebra and representation

Expanding a(x−x1)(x−x2) gives b=−a(x1+x2) and c=ax1x2. Substitution
into D=b²−4ac yields D=a²(x1−x2)². With distinct roots and nonzero d,
choose a=d/(x1−x2), then flip all three signs for the second equation.
A double root requires d=0 and leaves the scale free. The archive's
“for any a in R” text is preserved, although a must be nonzero for a
quadratic. Two zero roots give the short form ax²=0. Inconsistent
inputs retain both historical error strings.

[Fraction objects](fraction.inc) retain the indirect load, simplify and
write methods of fraction.class. Signed relative offsets avoid absolute
function pointers. Each object stores unsigned magnitudes and a separate
sign. The binary GCD from math.inc strips common powers of two, orders
odd operands by XOR swap, subtracts and restores the common shift.
DIV produces decimal digits backwards in the leaf red zone. A term skips
zero coefficients, unit numerators before variables and unit denominators.
The three terms need at most 135 bytes per polynomial. Two polynomials,
three echoed 20-byte integers and under 256 framing bytes fit in 1024 bytes.

## Input and verification

[The shared reader](../../../lib/cgi/post.s) walks envp after argv, reserves the declared
body with brk and reads exactly CONTENT_LENGTH bytes. Accept 1..4096
bytes with d, x1 and x2 once each in any order, ASCII digits and optional
minus or encoded plus (%2B or %2b). Values and arithmetic intermediates
must fit signed 64 bits. Invalid POST data, overflow and I/O errors return
1. Other methods exit 0 silently. No user text is copied into JSON.

`make variants` checks GNU as listings and GNU ld PIE builds with and
without an interpreter, each stripped and DWARF. Neither uses a CRT.
Select the static PIE with `make LINK=static`. Python checks the protocol,
245 signed combinations against exact fractions, encoding, truncated and
malformed bodies, overflow and /dev/full. `make probe` uses GDB for signed
standalone fractions. `make clean` removes local builds.
