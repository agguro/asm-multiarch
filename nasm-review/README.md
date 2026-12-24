# GNU as review tree

Paths mirror nasm-archive. Source files use GNU as Intel syntax and the
.s extension. Run commands from nasm-review (some paths are relative).
No NASM installation is needed to assemble the ports.

    make check
    make smoke

The first target assembles each entry in status.tsv with fatal warnings
and reads the objects with objdump and readelf. The second links and runs
examples/basics/hello.s and compares its output. For an individual program:

    as --64 -o hello.o examples/basics/hello.s
    ld -o hello hello.o
    ./hello

## Scope and limitations

- 194 sources, including routines, alternative implementations, five
  32-bit MASM examples and one shared modulo97 macro template. Most NASM
  macros and includes are expanded inline. The original comments, build
  systems and supporting non-assembly projects are not mirrored wholesale.
- The other 383 .asm paths are 368 bundled NASM test fixtures, ten
  Automake/Qt Creator scaffolding templates and five keygen/brute-force
  sources. Empty directories are local only; Git does not track them.
- status.tsv lists object assembly modes, not execution modes. The 16-bit
  examples use .code16 in ELF32 objects. Original org directives are notes,
  not load addresses. Boot images still need layout, linking and testing.
- Assembly success does not establish runtime equivalence. Some sources
  need external libraries, calling programs or other objects. In particular
  optimizingstep files expect array and array.length from the parent.
- The GTK icon examples use pictures/logo.png and pictures/picture.png from
  the archive because the original Resources PNGs are missing. The ftok and
  pagesize ports use expanded Linux definitions in place of a missing include.
- Review historical examples before running them. No firmware or devices
  are needed for the checks above. Refer to the corresponding original
  paths for full attribution, licensing and historical notes.
