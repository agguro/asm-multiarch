# String values and addresses in a shared library

The [subtree and staging versions](../../../../x86_64/examples/libraries/dynamic-library/README.md)
demonstrate direct exported data access, value getters and setters, and
slot indirection. The Armv8-A PIE uses GOT entries for hellostring and its
eight-byte hellostring.pointer and hellostring.length slots. The library
uses symbolic binding, RELRO and ordinary private data for redirection.

| AAPCS64 function | Arguments | Result |
| --- | --- | --- |
| GetString | None | Borrowed bytes x0 and count x1 |
| GetStringPointer | None | Addresses of the pointer and count slots in x0 and x1 |
| SetString | Bytes x0 and count x1 | Store through the current slots |
| SetStringPointer | Slot addresses x0 and x1 | Select or copy as described below |
| WriteExternalString | Bytes x0 and count x1 | Single stdout write result x0 |
| WriteInternalString | None | Single stdout write result x0 for current bytes |

Allow volatile registers and flags to change. Keep the bytes readable.
Serialize changes to this process-wide state. VARIANT=redirect retains
the caller’s slot addresses, which must stay alive and writable.
VARIANT=copy snapshots the values in the library slots. Later changes
to caller slots affect only the redirect version.

Use `make` for redirect release, `make VARIANT=copy debug` for copy DWARF,
or `make again` to rebuild. Listings accompany both modes. The loader
finds libhello.so via $ORIGIN. `make variants` passed four QEMU builds,
all nine exports, address identity, mutation, setter write-through,
eight exact output lines and /dev/full. Native Callgrind remains unrun.
