# Reusable checksum command

The [include](../../../include/validation/mod97.inc) is a template as in
the original project. Only a consumer assembles it. This directory supplies
a four-digit teaching example. Define check_number to consume RAX and set
carry for an invalid checksum, then invoke modulo_program with command,
purpose, length and title. The stack is aligned for library calls.

Build with `make`. Run `build/release/archive/mod97template 0101` for
a matching raw remainder. The programs print legal number or illegal number
for an input, or usage for the wrong argument count. All three return
zero as in the original. Failed output returns 1. Use only synthetic data.

The archive and tui/modulo97 templates use lowercase module names. The
subtree template/mod97.template and basics callers capitalize the library
names and retain an older copyright line. The maintained include resolves
the inconsistent historical relative paths. Review and staging embed
the template in consumers. Here each caller builds a private archive from
the shared PIC source and uses RIP-relative message addresses.

`make variants` tests archive and basics in release and DWARF configurations.
Each uses a separate build directory and listing. Tests exercise every
suffix for five synthetic prefixes, malformed input, usage and failed
writes. `make MODE=debug CONFIG=basics callgrind` profiles usage.
