# Belgian ID card checksum

This educational example checks exactly 12 ASCII digits, including
the two-digit suffix. Supply only synthetic strings. The verdict concerns
historical arithmetic alone. It cannot establish real-world validity.

Compare the suffix to the raw remainder of the prefix. A zero remainder uses 00.

Build with `make` and pass one synthetic argument to
`build/release/archive/beidcard`. Omit it for usage. The historical usage name is beid.
The archive, subtree and GNU conversions use the same arithmetic.
`make variants` checks the archive and basics symbol spellings, usage,
bad lengths, non-digits, 500 suffix cases and failed writes in release
and DWARF builds. See the [template](../mod97template/README.md)
for return codes, private archives and Callgrind instructions.
