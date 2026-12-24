# Generator template

Roberto Aguas Guerreiro [agguro]. [generator_template.s](generator_template.s)
combines both tui/pseudo_random templates and the libchaos math hook
as in the [x86 implementation](../../../../x86_64/lib/random/generator_template/README.md).
The [seed helper](../seed.inc) implements init_entropy with a seed
in a0. Zero selects realtime seconds XOR nanoseconds. Return the
installed seed in a0, zero on clock failure.

Each getter calls _do_math once without arguments. The [default hook](constant.inc)
ignores the seed and returns 0xDEADBEEFCAFEBABE in a0. To replace it,
assemble with --defsym external_hook=1 and link a separate definition.
The hook must obey LP64D. Callers allow volatile register changes.

| Getter | Result |
|---|---|
| get_random_int64 | Entire hook word in a0 |
| get_random_int32 | Upper 32 bits zero-extended in a0 |
| get_random_float32 | Low 23 bits divided by 2²³ in fa0 |
| get_random_float64 | Low 52 bits divided by 2⁵² in fa0 |

Check the D bit of AT_HWCAP before the floating getters. They insert the fraction
under the exponent of one and subtract 1.0, using a PC-relative load
by default or a transfer from the integer constant with CONFIG=immediate.

Run `make` for PIC archive and shared builds. Default `make -j4 test-all`
verified both configurations and both modes under QEMU. Each probe
passed three default cases per linkage plus 27 cases for the replacement
shared hook, including alignment and exact floating-point boundaries.
