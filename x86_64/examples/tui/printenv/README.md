# Display environment values

Use an isolated environment: running without names prints every entry,
which can expose secrets in a real shell.

    make
    env -i SAMPLE=green ./build/release/subtree/printenv SAMPLE
    make VARIANT=archive
    env -i SAMPLE=green ./build/release/archive/printenv --null SAMPLE

The first writes green plus newline; the second writes green plus a zero
byte. With no names, print NAME=VALUE pairs in environment order. Use
-0 or --null, --help, --version, or -- before names starting with a dash.
Exit 0 for success, 1 for any missing name (other requests continue),
2 for invalid options or output errors. No CRT.

The original NASM example and review use SCASB and byte writes; the
subtree and staging use strlen and print_stringz. Both are retained,
including the different help/version texts. The archived attribution
mentions the GNU original by David MacKenzie and Richard Mlynarik,
Copyright (C) 2011 Free Software Foundation, Inc., GPLv3 or later, and
the NASM version by Agguro. The version strings are historical labels;
both implementations here are GNU as AT&T.

Corrections include exact option and NAME= matching, all requested names,
bounded reads up to NUL, aligned calls and a length-one write for --null.
Errors now go to stderr with nonzero status. See [I/O helpers](../../../lib/io/README.md).
Use make check, test, smoke, debug, release, size, disasm or clean. Make
variants exercised both modes and implementations and switched back.
Each passed 17 synthetic cases, always with an explicit replacement envp.
