# UUID-shaped output

This Linux AMD64 formatting demo **does not generate unique IDs**.
The archive reports repeated strings. Neither example sets UUID version
or variant bits. Do not use the output as a token or database key.

With user-mode RDTSC enabled, run `make` and
`build/release/subtree/uuid`. The subtree and staging design samples
once per digit and fills a template, then uses print_stringz, strlen
and write_span. The length table replaces absolute group pointers.

Run `make VARIANT=archive debug` and `build/debug/archive/uuid` for the
NASM/review split timestamp samples, in-place second conversion pass
and ten-entry writev. Runtime pointer construction keeps the image
position-independent. Short writes or reported failures exit 1.

Both use [xorshift_step](../../../lib/math/README.md). With GNU binutils
and Python 3, `make variants` passed 16 exact layout checks and a
/dev/full failure per native release and DWARF build. Check the update
separately with `make -C ../../../lib/math test`.
