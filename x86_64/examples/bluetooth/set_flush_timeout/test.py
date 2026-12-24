"""Script loaded with the shared exchange context manager by fixture.py."""
lookup = bytes.fromhex("5e 4d 3c 2b 1a 02 01 00")
handle = b"\x23\x01"
done = bytes.fromhex("04 0e 06 01 28 0c 00") + handle
for result in (done, done[:-1], done[:-3]+b"\x01"+handle, done[:-2]+b"\x12\x34", b""):
    with exchange(b"Fixture accepted flush timeout.\n" if result == done else None) as peer:
        assert peer.recv(64) == lookup
        peer.sendall(lookup + handle)
        assert peer.recv(64) == bytes.fromhex("01 28 0c 04 23 01 a0 0f")
        peer.sendall(bytes.fromhex("04 0e 03 01 00 00"))
        if result:
            peer.sendall(result)
with exchange(None) as peer:
    assert peer.recv(64) == lookup
    peer.sendall(lookup)
print("six timeout fixture cases passed")
