# Four increments and a finite loop

Karsten Scheibler, 2004-AUG-09, https://asm.sourceforge.net/articles/smc.html.
The i386 example uses absolute pointers to its hexadecimal printer and
copied instructions. This requires a fixed ELF32 layout. The copy
contains eight one-byte increments. Four are replaced by NOP before
entering the copy, so EBX reaches four. The original overwrites the
immediately following instructions during execution. This port defers
execution until the write phase ends and avoids depending on prefetch.

The second demonstration replaces the repeat site's first instructions
with a fixed exit sequence. It performs the edit from a separate page
so no page needs simultaneous write and execute access. The notice
appears exactly once. Run `make test-all` to check the hexadecimal line,
notice and exit in release and DWARF under qemu-i386.
