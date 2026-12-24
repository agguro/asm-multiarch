# A greeting through assembly main

Run `make` and `build/release/hello-main` for “Hello world from main”
followed by LF. The [entry shim](../../../lib/system/start_main.s)
supplies argc, argv and envp. The original explicit frame and callable
main survive the retirement of the old generator. The
[print adapter](../../../lib/io/print.s) uses write_span. Main returns
0 on success or 1 on write failure. No CRT is required.

`make test-all` checks exact output and failed writes for stripped
release and DWARF builds. Use `make check` for ELF inspection.
