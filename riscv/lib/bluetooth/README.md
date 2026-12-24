# Bluetooth address conversion

[address.s](address.s) follows [the x86_64 helpers](../../../x86_64/lib/bluetooth/README.md)
from the L2CAP and RFCOMM examples. Both RV64GC LP64D leaves reverse
the six octets between printed and socket order. Provide disjoint byte
buffers. No system or library calls are required.

* parse_bdaddr takes a six-byte destination in a0 and a NUL-terminated
  string in a1. It requires six pairs of ASCII hex digits separated by
  colons. Returns 0 or -1 in a0. Failure may leave partial output.
  Clobbers a0–a6 and t0.
* format_bdaddr takes an 18-byte destination in a0 and six input bytes
  in a1. It writes uppercase text with a terminator. No return value.
  Clobbers a0, a2–a5 and t0.

Use [the cross tools](../../README.md) with `make` for address.a and
address.so under build/release/default. Use `make check`, `make test-all`
or `make clean`. The archive-linked QEMU probe uses regular file input.
Both modes passed 1,536 guarded conversions and five malformed strings.
