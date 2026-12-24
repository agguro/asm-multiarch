# A handwritten ELF64 executable

The archived system example, review and identical system subtree NASM
source use a single syscall site. CONFIG=shared preserves its 30-byte
instruction block. A push and pop replace the original AL-only update,
so a failed write cannot leave a negative syscall number and loop.
CONFIG=separate preserves the basics subtree macro's separate write and
exit calls. Both exit zero even on failed output, as originally intended.

Run `make variants` to build both release and debug objects, inspect the
headers and instructions, create byte dumps and execute both images
with normal stdout and /dev/full. `make dump` uses od. DWARF stays
in the intermediate object. Run `build/release/shared/elf64header` to
print Hello, world!

The linker resolves absolute addresses at 0x400000 and emits only raw
bytes. The first 64 bytes describe ET_EXEC, followed by one 56-byte RX
program header with 2 MiB alignment. The entry is 0x400078. There is
no interpreter, section table or separate stack header. These fixed
addresses are the reason for the non-PIE exception. The two measured
sizes are 164 and 173 bytes. The old basics commentary quoted 171.

The historical sources credit the tiny ELF tutorials by Breadbox
(http://www.muppetlabs.com/~breadbox/software/tiny/teensy.html)
and http://blog.markloiseau.com/2012/05/tiny-64-bit-elf-executables/.
