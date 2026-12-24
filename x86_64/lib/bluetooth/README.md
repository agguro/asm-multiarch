# Bluetooth address conversions

[address.s](address.s) contains two direct leaf or local-call routines.
The input and output buffers must be disjoint.

* parse_bdaddr takes a six-byte destination in RDI and a terminated
  colon-separated address in RSI. Two ASCII hex digits per octet are
  required. EAX returns 0 or -1. Invalid text may partially update the
  output. RAX, RCX, RDX, RSI and flags change.
* format_bdaddr takes an 18-byte destination in RDI and six bytes in
  RSI. It writes uppercase text with separators and a NUL. RAX, RCX,
  RDX, RDI, R8 and flags change.

Both reverse the octet order between display and socket layouts.
Run the Bluetooth examples' fixture tests to exercise these conversions.

`make test-all` builds address.a and address.so in release and debug
directories. Each library test checks 1,536 synthetic round trips,
buffer guards and five malformed inputs. No sockets are involved.
