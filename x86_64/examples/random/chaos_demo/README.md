# Two generator calls

Roberto Aguas Guerreiro [agguro]. This Linux AMD64 PIE requires SSE4.1.
It calls init_entropy with zero for automatic seeding, prints one sample,
then uses 0x1234567890ABCDEF and prints a second. Each line contains
16 uppercase hexadecimal digits. Exit status 1 reports a failed write.

* `make` and `build/release/libchaos-preserve/chaos_demo` reproduce the
  NASM recipe's shared [libchaos](../../../lib/random/libchaos/README.md)
  dependency via $ORIGIN. Both lines read DEADBEEFCAFEBABE.
* `make PROVIDER=liblcg` embeds [liblcg](../../../lib/random/liblcg/README.md)
  as in staging. Its first line varies and its second is 0000000092C5EE90.
* `SAVE=preserve` keeps the NASM integer and XMM scratch registers.
  `SAVE=volatile` uses the GNU-as sibling's SysV caller-saved convention.

The [shared hexadecimal source](../../../lib/conversion/hex_legacy.s)
spreads nibbles and adjusts sixteen bytes with SIMD. The demo enables
chaos_display for the original qwordbin2hexascii ABI. Pass a quadword
in RDI and store RAX then RDX for left-to-right ASCII. Use these objects
separately from the conversion library's units-first entry of the same name.

GNU binutils also build chaos_demo.a and chaos_demo.so as in the subtree
library recipe. Their callable entry chaos_run takes no arguments and
returns status in EAX. The archive requires the selected provider when
it is external. `make variants` checks both providers and save policies
in release and DWARF. Python runs the PIE, archive consumer and shared
entry in a temporary directory, verifies the digits and checks /dev/full.
Use `make clean` to remove local files.
