"""Check port boundaries, address bytes and a disposable loopback transfer."""
import ctypes as c
import socket
import sys

lib = c.CDLL(sys.argv[1])
lib.local_address.argtypes = [c.c_char_p, c.c_void_p]
lib.local_connect.argtypes = [c.c_char_p]
lib.local_connect.restype = c.c_long
lib.send_request.argtypes = [c.c_int, c.c_char_p, c.c_size_t]
lib.send_request.restype = c.c_long
addr = c.create_string_buffer(18)
for text in (b"", b"80", b"1023", b"65536", b"010240", b"1x24", b"-1234"):
    addr.raw = b"!"*18
    assert lib.local_address(text, c.byref(addr, 1)) == -22
    assert addr.raw == b"!"*18
for port in (1024, 1025, 8080, 65535):
    assert lib.local_address(str(port).encode(), c.byref(addr, 1)) == 0
    assert addr.raw == b"!\2\0"+port.to_bytes(2, "big")+b"\x7f\0\0\1"+bytes(8)+b"!"
with socket.socket() as listener:
    listener.settimeout(2)
    listener.bind(("127.0.0.1", 0))
    listener.listen(1)
    fd = lib.local_connect(str(listener.getsockname()[1]).encode())
    assert fd >= 0
    with socket.socket(fileno=fd) as client, listener.accept()[0] as peer:
        peer.settimeout(2)
        data = bytes(range(256))*8
        assert lib.send_request(fd, data, 0) == 0
        assert lib.send_request(fd, data, len(data)) == 0
        client.shutdown(socket.SHUT_WR)
        with peer.makefile("rb") as stream:
            assert stream.read() == data
        assert lib.send_request(fd, data, 1) == -32
print(sys.argv[1], "port bounds, guards, 2048 loopback bytes and EPIPE passed")
