# Josephus for a circle of ten

Remove 2, 4, 6, 8 and 10, then continue around the remaining positions.
The result is visible at survivor_ready in x0. The only output is
`This program must be viewed in a debugger.` followed by a newline.

The [DWARF](../../../../nasm-archive/projects/Josephus-Problem/) and
[ordinary](../../../../nasm-archive/projects/josephus-problem/) sources
differ only in their filename comment. Both review ports and staging
preserved carry rotation. The [x86_64 revision](../../../../x86_64/examples/algorithms/josephus/)
corrected unsigned handling. This Armv8-A port uses the same
[bisection and rotation](../../../lib/math/README.md) with AAPCS64 and
[write_span](../../../lib/io/README.md). Sources cite Hacker's Delight
(second edition) and [Numberphile](https://www.youtube.com/watch?v=uCsD3ZGzMgE).

Use [the cross tools](../../../README.md) from this directory.

```sh
make release debug
qemu-aarch64 -L /usr/aarch64-linux-gnu build/debug/default/josephus
make check smoke size disasm
make test-all
make -C ../../../lib/math test-all
make pristine
```

With a target debugger, break at survivor_ready and inspect x0 before
stepping. Python checked the relocated label with QEMU 7.2 CPU traces
and GNU nm. Both modes showed 5 and the exact message. The math tests
separately cover 677 sizes. The trace parser depends on QEMU log syntax.
