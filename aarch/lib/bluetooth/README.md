# Bluetooth address conversion

[address.s](address.s) follows [the x86_64 helpers](../../../x86_64/lib/bluetooth/README.md)
from the L2CAP and RFCOMM examples. Both Armv8-A AAPCS64 leaves reverse
the six octets between printed and socket order. Provide disjoint byte
buffers. No system or library calls are required.

* parse_bdaddr takes a six-byte destination in x0 and a NUL-terminated
  string in x1. It requires six pairs of ASCII hex digits separated by
  colons. Returns 0 or -1 in w0. Failure may leave partial output.
  Clobbers x0–x6 and NZCV.
* format_bdaddr takes an 18-byte destination in x0 and six input bytes
  in x1. It writes uppercase text with a terminator. No return value.
  Clobbers x0, x2–x5 and NZCV.

Use [the cross tools](../../README.md) with `make` for address.a and
address.so under build/release/default. Use `make check`, `make test-all`
or `make clean`. The archive-linked QEMU probe uses regular file input.
Both modes passed 1,536 guarded conversions and five malformed strings.
