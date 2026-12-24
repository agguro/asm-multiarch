# Single-bit objects

The NASM projects/OOP/Bits and Databus classes differ in comments
and whitespace. [bit.s](bit.s) follows the [x86 implementation](../../../x86_64/lib/oop/README.md)
with a shared update path and five indirect methods.

Use [bit.inc](../../include/oop/bit.inc) with bit_object in writable
data. Each 72-byte object holds an initially zero value, five aligned
method pointers and three null callbacks. Use bit_bind to associate
on_changed, on_set or on_reset with a handler. The bit_call macro
loads the method from its slot and passes that slot address in x0.

BITLoad takes w1 equal to zero or one. BITSet, BITReset, BITInvert and
BITLoad return the resulting value in w0 and set carry on change.
BITGet only changes x0. Other methods may change AAPCS64 volatile
state. Handlers receive the object address in x0. Avoid recursive
mutation. A change callback runs before the state callback. A repeated
assignment still invokes the state callback.

Run `make` for bit.a, bit.so and a PIE probe. The loader relocates the
writable method pointers. `make -j4 test-all` checks both modes, the
shared exports and relocation counts. Archive probes under QEMU verified
aligned calls, object identity, state, carry after callbacks overwrite
flags, and four change, three set and two reset notifications.
