# UUID-shaped output

This formatting demo can repeat values. It sets neither version nor
variant bits. Do not use the output as a database key or token.

Use `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/subtree/uuid`.
The [subtree version](../../../../x86_64/examples/tui/uuid/README.md)
uses one CNTVCT_EL0 sample per digit, a template with separators and
print_stringz. `make VARIANT=archive` selects the two-sample method of
nasm-archive/examples/basics/uuid.asm. It combines the first low half
with the second high half, converts the resulting nibbles in place and
constructs ten writev entries at runtime.

Both need user access to the virtual counter and call
[xorshift_step](../../../lib/math/xorshift_step.s). Short or failed
output exits 1. `make variants` verifies 16 layouts plus /dev/full in
each release and debug build. `make -C ../../../lib/math test-all`
checks the three XOR shifts separately. No uniqueness test is implied.
