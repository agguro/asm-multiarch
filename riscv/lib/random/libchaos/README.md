# Constant provider

Roberto Aguas Guerreiro [agguro]. [libchaos.s](libchaos.s) implements
the [x86 constant provider](../../../../x86_64/lib/random/libchaos/README.md)
from examples/tui/pseudo_random. It exercises linkage without state
or entropy. The separate generator template exposes a math hook.

init_entropy ignores a0 and returns void. get_random_number takes
no arguments and returns 0xDEADBEEFCAFEBABE in a0. Dword callers
read 0xCAFEBABE in the low word. Other registers remain unchanged.

Run `make` for PIC libchaos.a, libchaos.so and listings. Both modes
of `make -j4 test-all` passed preserved-register checks and 192
returns across three seed choices per archive and shared caller
under QEMU.
