# Constant generator test double

Roberto Aguas Guerreiro [agguro]. This preserves the dummy library
from examples/tui/pseudo_random/libchaos and its GNU-as staging copy.
Use it to check a caller's linkage and return width. The separate
tui/pseudo_random/libchaos math hook belongs to the generator template.

The Linux AMD64 SysV entry `init_entropy` ignores RDI and returns void.
`get_random_number` takes no arguments and returns 0xDEADBEEFCAFEBABE
in RAX. The original comments describe a dword interface, so a caller
reading EAX receives 0xCAFEBABE. No state or entropy is used.

`make` builds libchaos.a, libchaos.so and a listing with GNU binutils.
`make test-all` checks exports, ELF metadata, the static register probe
and both return widths with ctypes for release and DWARF. `make clean`
removes generated files.
