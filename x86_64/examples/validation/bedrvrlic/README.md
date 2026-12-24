# Belgian drivers license checksum

This educational example checks exactly 10 ASCII digits, including
the two-digit suffix. Supply only synthetic strings. The verdict concerns
historical arithmetic alone. It cannot establish real-world validity.

Compare the suffix to 97 minus the prefix remainder. A zero remainder uses 97. The original transforms the suffix and checks the rebuilt number. Reject suffixes above 97 before the subtraction to prevent a borrow into the prefix.

Build with `make` and pass one synthetic argument to
`build/release/archive/bedrvrlic`. Omit it for usage.
The archive, subtree and GNU conversions use the same arithmetic.
`make variants` checks the archive and basics symbol spellings, usage,
bad lengths, non-digits, 500 suffix cases and failed writes in release
and DWARF builds. See the [template](../mod97template/README.md)
for return codes, private archives and Callgrind instructions.
