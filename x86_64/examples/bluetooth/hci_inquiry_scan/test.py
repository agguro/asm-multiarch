"""The fixture supplies synthetic addresses, never observations of devices."""


def event(kind, data):
    return bytes([4, kind, len(data)]) + data


def begin(peer):
    assert peer.recv(64) == b"fixture:results"


done = event(1, b"\0")
with exchange(b"") as peer:
    begin(peer)
    peer.sendall(done)
for bad in (b"", b"\4\2", b"\4\2\2\1", event(2, b"\2"), event(1, b"\1")):
    with exchange(None) as peer:
        begin(peer)
        if bad:
            peer.sendall(bad)
keys = [bytes([i, 0, 0, 0, 0, 2]) for i in range(17)]
names = [b"a"*248, b"abc\0padding", b"no", b"\033x"] + [b"fixture"]*12
labels = [b"a"*248, b"abc", b"[unknown]", b"?x"] + [b"fixture"]*12
expected = b"".join(b"02:00:00:00:00:%02X  " % i + name+b"\n" for i, name in enumerate(labels))
with exchange(expected) as peer:
    begin(peer)
    for group in (keys[:3], keys[3:]):
        peer.sendall(event(2, bytes([len(group)]) + b"".join(k+bytes(8) for k in group)))
    peer.sendall(done)
    for i, name in enumerate(names):
        assert peer.recv(64) == keys[i]
        peer.sendall(event(7, b"\0"+keys[-1]+b"other"))
        peer.sendall(event(7, bytes([i == 2])+keys[i]+name))
print("event replay, 16-record limit and bounded names passed")
