# Synthetic inquiry event decoder

The owner reserves all inquiry tests under TASK.md (385ead9d2).
Runtime status for raw inquiry is **NOT_RUN / OWNER_TEST_PENDING**.
Active inquiry is **OWNER_IMPLEMENTATION_PENDING** under e4a9e004f. The architecture runner skips
this directory, including offline tests. The historical results below
apply only to the earlier offline decoder.

## Historical fixture behavior

The fixture replayed fabricated records over ./controller.sock
in a private temporary directory. The program sends fixture:results,
collects up to sixteen addresses from 14-byte entries, then sends each
six-byte key to the fixture for a name event. It ignores unrelated names,
checks lengths and status, and prints uppercase addresses, two spaces
and a name or [unknown]. A full 248-byte name needs no trailing NUL.
ASCII controls are replaced to avoid terminal escape sequences.

The subtree and staging example used raw HCI inquiry and name commands.
This port covers the response decoding and display only. No live scan,
radio commands or device integration are provided or tested. Tests cover
empty, malformed, failed, multiple and oversized record sets, mismatched
keys, a full name, a short terminated name and the fallback label.
