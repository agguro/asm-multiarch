# Five-second delay

The standalone program at
`9ed3809f0:x86_64/examples/tui/basics/sleep/sleep.asm` and its
[x86_64 port](../../../../../x86_64/examples/tui/basics/sleep/README.md)
use the same two lines. No arguments or input are needed.

    sleeping for 5 seconds...
    back up and running.

The Armv8-A PIE calls [write_span](../../../../lib/io/README.md) and
[sleep](../../../../lib/system/README.md) using AAPCS64 without libc.
The second line follows a successful five-second delay. Output or sleep
errors exit 1. Success exits 0.

Run `make` and `qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/sleep.stripped`.
The build keeps a symbol-bearing copy for inspection and assembler
listings alongside objects. `make test-all` checks the stripped release
and DWARF versions for elapsed time, exact output and read-only stdout.
`make profile` records guest instructions and translated block execution
in build/debug/trace.log. Host Callgrind would measure the emulator.
