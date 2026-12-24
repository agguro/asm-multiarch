# Two generator calls

Roberto Aguas Guerreiro [agguro]. This [x86 demo](../../../../x86_64/examples/random/chaos_demo/README.md)
from tui/pseudo_random compares automatic initialization with the
fixed seed 0x1234567890ABCDEF. Each line contains sixteen uppercase
hexadecimal digits.

* `make` and `qemu-riscv64 -cpu rv64,v=true,vlen=128,vext_spec=v1.0 -L /usr/riscv64-linux-gnu build/release/libchaos-preserve/chaos_demo`
  select the shared [constant provider](../../../lib/random/libchaos/README.md)
  via $ORIGIN. Both lines contain DEADBEEFCAFEBABE.
* `make PROVIDER=liblcg` embeds the [congruential generator](../../../lib/random/liblcg/README.md).
  The second line contains 0000000092C5EE90.
* SAVE=preserve saves the four vector scratch registers in the
  formatter. SAVE=volatile permits the LP64D volatile clobbers.

The [hexadecimal source](../../../lib/conversion/hex_legacy.s) is
assembled separately with chaos_display for this demo. Its private
qwordbin2hexascii convention takes a0 and returns display bytes for
stores of a0 then a1. Keep this object separate from the units-first
conversion library. Check HWCAP V before calling chaos_run, which
takes no arguments and returns zero or one for failed output in a0.
The supplied entry point returns 77 if V 1.0 is absent.

`make -j4 test-all` or `make variants` exercises both providers and
both save policies in release and debug builds. Each QEMU test ran
the PIE, an archive caller and a shared caller, including /dev/full.
The latter two checked four display vectors and the preservation
contract where selected at VLEN 128 and 256. All refused execution without V.
