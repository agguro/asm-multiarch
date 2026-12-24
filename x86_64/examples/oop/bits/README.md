# Two bit objects

Agguro's first OOP experiment in projects/OOP/Bits uses two independent
bits. Run `make` and `build/release/bits`. A transition prints the change
callback first, then the state callback. Repeating a state prints only
the latter. Get returns DL silently. The program checks carry on every
mutation and DL after each Get. A mismatch or failed write exits 1.

The archive, GNU-as review and staging pass the address of a method slot
in RAX. The [class](../../../lib/oop/bit.s) keeps this dispatch and the
shared method tails. It saves the change predicate across callbacks to
implement the documented carry result. Passing the instance in RDI
lets a single handler per event select the correct name.

## Class contract

Include [bit.inc](../../../include/oop/bit.inc) with the architecture
include path, assemble bit.s with the same path and link both objects
into a Linux AMD64 PIE with an interpreter for writable data relocations.
Use `bit_object a` in writable data to create a zero bit with five method
pointers and three null handlers, aligned to eight bytes. Use
`bit_bind a, on_changed, handler` to register a callback. The other
events are on_set and on_reset. Null callbacks are skipped.

Call `bit_call a, bit_set`, bit_reset, bit_invert, bit_load or bit_get
with a 16-byte aligned stack. Load takes DL=0 or 1. Mutations return
DL and CF=1 for change or CF=0 for no change. Callbacks receive the
object address in RDI and follow SysV. Avoid recursive modification.
Caller-saved registers and flags may change. Direct stores bypass events.

`make test-all` checks style, ELF metadata, exact traces and /dev/full
in stripped and DWARF builds. `make again` forces a rebuild with listings
without touching sources. `make clean` removes local build products.
