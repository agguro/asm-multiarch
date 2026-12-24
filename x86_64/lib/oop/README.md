# One-bit methods

The [layout macros](../../include/oop/bit.inc) allocate a writable
72-byte object with a value, five methods and three optional callbacks.
Use bit_object in writable data, bit_bind for an event handler and
bit_call for dispatch. Link bit.a or bit.so. No C runtime is required.

[BITGet, BITSet, BITReset, BITLoad and BITInvert](bit.s) take the address
of the appropriate method slot in RAX. BITLoad consumes DL equal to
zero or one. DL returns the resulting value. Mutators report a change
in carry and may overwrite SysV volatile registers and flags. BITGet
changes only DL. The change callback runs before the set or reset
notification. Each receives the object pointer in RDI and must avoid
recursive mutation. Maintain SysV stack alignment at the call site.

`make test-all` checks both builds with an assembly caller. It exercises
every method, repeated assignment, callback counts, stack alignment and
carry after the callbacks overwrite flags and argument registers.
