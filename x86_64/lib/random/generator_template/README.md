# Generator template

Roberto Aguas Guerreiro [agguro]. This Linux AMD64 SysV template combines
the two generator_template.asm sources and the _do_math hook from
tui/pseudo_random/libchaos/libchaos.s. The default hook always returns
0xDEADBEEFCAFEBABE, independent of the seed. It demonstrates type
conversion. The [constant provider](../libchaos/README.md) has a different API.

| Entry | Input and output |
| --- | --- |
| init_entropy | RDI seed, zero selects CLOCK_REALTIME seconds XOR nanoseconds. RAX returns the stored seed, zero on clock failure. |
| _do_math | No arguments, quadword in RAX |
| get_random_int64 | No arguments, full hook word in RAX |
| get_random_int32 | No arguments, high dword in EAX |
| get_random_float32 | No arguments, low 23 bits divided by 2²³ in XMM0 |
| get_random_float64 | No arguments, low 52 bits divided by 2⁵² in XMM0 |

Each getter invokes the hook once. SSE and SSE2 construct a significand
in [1,2) then subtract one. The default loads 1.0 via RIP as in the
GNU-as sibling. `CONFIG=immediate` uses register transfers as in NASM.
The staged explicit seed copy and full-width masks are retained.
Calls align the stack for a replacement hook. Define `external_hook=1`
with GNU as --defsym and link an object defining _do_math to replace
the constant. A hook included in the same translation unit can use
the local seed from [seed.inc](../seed.inc).

`make` builds PIC static and shared libraries with GNU binutils.
`make variants` checks both configurations in release
and DWARF modes, with ELF checks and Python ctypes tests of the supplied
hook and an assembly replacement testing stack alignment and boundary
values. `make clean` removes local builds.
