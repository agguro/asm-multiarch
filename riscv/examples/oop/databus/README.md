# Databus composition

The archive's OOP/Databus example assembles eight separate [bit objects](../bits/README.md)
behind a table of pointers. This illustrates composition. A standalone
bit and lane zero receive change callbacks. Other event pointers stay
null and the class skips them. Run `make` and `qemu-riscv64 -L /usr/riscv64-linux-gnu build/release/default/databus`
to see three “bit has changed” lines followed by three “databus has
changed” lines. Each lane finishes high in the default configuration. A failed write or failed
change flag or value check exits 1.

[databus.inc](../../../include/oop/databus.inc) includes bit.inc. Declare
`databus bus` in writable data. Lane 0 represents the least significant
bit. Use `bus_call bus, 3, bit_invert` or any other bit method with the
same a1 input, a0 result and a1 change flag contract. Use `bus_bind bus, 3, on_set, handler` to
install an event. Direct access via `bus_address bus, 3` returns the
instance in a0. A store to bit_value bypasses callbacks.

Both historical GNU-as versions expand the archive's callback selection
for lane zero. The unused archive OnSet macro writes the Set method
offset. The maintained binding macro restricts destinations to event
slots. `make CONFIG=events` enables a test configuration with all three
handlers per lane, including repeated loads. Its 75 callback lines test
that registration leaves the methods callable.

Linux RISC-V 64 PIE with GNU as, ld, the shared bit class and write_span.
`make variants` checks both configurations in release and DWARF,
including exact output and /dev/full. `make again` forces a rebuild
with listings. `make clean` removes local build products.

Both configurations passed the [x86 traces](../../../../x86_64/examples/oop/databus/README.md)
under QEMU. The PIE loader relocates 45 method slots and eight lane
pointers. The events configuration ends with every lane reset.
