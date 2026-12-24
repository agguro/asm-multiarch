# High-word congruential generator

Roberto Aguas Guerreiro [agguro]. This Linux AMD64 SysV module implements
the two-entry interface from both tui/pseudo_random/liblcg copies.

* `init_entropy` takes a seed in RDI and returns the stored value in RAX.
  Zero selects CLOCK_REALTIME seconds XOR nanoseconds. A failed clock
  read installs zero without reading uninitialized storage.
* `get_random_number` updates the shared quadword as
  `(69069 * seed + 362437) mod 2^64` and returns the high dword in EAX.
  The low half remains part of the next state. Serialize access to this
  single stream. This generator is for educational use.

`make` builds PIC liblcg.a and liblcg.so with GNU binutils under
build/release/imul. The default uses the staged immediate IMUL.
`make CONFIG=mul` retains the NASM full product with a volatile register
so RBX survives. Both retain identical low 64 bits. The only required
include is linux/time.inc.

`make variants` checks both multiplications in release and DWARF,
including listings, ELF and export inspection, an assembly callee-save
probe linked to the archive and Python ctypes comparisons of 6144
outputs per shared library. `make clean` removes local builds.
