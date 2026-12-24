# Four increments and one notice

Karsten Scheibler’s [i386 demonstration](../../../../x86_64/non-pie/legacy/smc_example2/README.md)
uses one-byte increments. Here four NOP words replace four ADDI words.
The first continuation prints the counter with the original ebx label.
A second site prints a notice and then becomes a fixed exit sequence.
The editor always runs from separate text.

See [build and permission checks](../README.md). Both QEMU modes
matched [the counter and notice](expected.txt) and exited silently
with status one on the forced initial failure.
