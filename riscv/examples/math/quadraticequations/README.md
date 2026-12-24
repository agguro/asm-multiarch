# Reconstruct a quadratic equation

The [archived HTML client](../../../../nasm-archive/projects/quadraticequations/index.html)
uses a local server. To exercise the RISC-V 64 CGI offline with synthetic input,
run the following from this directory.

```sh
make
body='d=3&x1=2&x2=-2'
printf %s "$body" | env -i REQUEST_METHOD=POST CONTENT_LENGTH=${#body} qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/dynamic/quadraticequations
```

As in [the maintained CGI](../../../../x86_64/examples/math/quadraticequations/README.md),
the text/html header precedes JSON. The signed square root d satisfies
d² = a²(x1−x2)². With distinct roots choose a = d/(x1−x2) and expand
a(x−x1)(x−x2). Negating all coefficients gives the second solution.
Equal roots require d=0 and leave a free scale. The historical wording
allows any real a, though a quadratic requires a nonzero scale.

[request.inc](request.inc) uses [cgi_read_post](../../../lib/cgi/README.md)
to read 1 through 4096 bytes. Supply d, x1 and x2 once each in any order
using ASCII digits with optional minus or %2B or %2b. Non-POST exits
silently. Invalid input, signed 64-bit intermediate overflow and I/O
errors return 1. Only formatted numbers enter the response.

[fraction.inc](fraction.inc) retains the archive fraction.class method
dispatch through signed relative offsets. Each object stores unsigned
magnitudes and a separate sign. The binary GCD from math.inc strips
common powers of two, orders odd operands by XOR swap and subtracts.
Decimal conversion reserves 32 aligned stack bytes. Each term needs at
most 45 bytes, so six terms, three 20-byte integers and less than 256
framing bytes fit the 1024-byte response.

`make variants` checks RV64GC PIEs with and without the loader
(LINK=dynamic or static), stripped release and DWARF with listings.
All four passed QEMU user tests of 245 exact fraction combinations,
encoding, boundaries, malformed and truncated bodies, overflow and
/dev/full. `make probe` covers eight standalone fraction cases.
