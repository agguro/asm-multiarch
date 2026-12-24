# Two passes through the counter

Karsten Scheibler, 2004-AUG-09, https://asm.sourceforge.net/articles/smc.html.
The subtree file is named example 3 although its header repeats example 2.
Absolute pointers to the printer and continuation use a fixed ELF32 layout.

Starting at five and incrementing eight times produces 0Dh. The first
continuation replaces ten bytes in the separate counter page, then
redirects the next continuation to exit. Three increments survive.
The original depends on the page-aligned address in EBX leaving BL zero.
Here the second pass explicitly starts at zero and prints 03h.
The counter is writable only while another page executes the change.

Run make test-all to verify both lines and termination under qemu-i386
in release and DWARF configurations.
