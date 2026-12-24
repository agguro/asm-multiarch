"""Exercise all octets at every position without opening sockets."""
import ctypes as c
from pathlib import Path
import sys

lib = c.CDLL(str(Path(sys.argv[1]).resolve()))
parse = lib.ipv4_parse
parse.argtypes = [c.c_char_p]
parse.restype = c.c_int64
reverse = lib.ipv4_reverse
reverse.argtypes = [c.c_uint32]
reverse.restype = c.c_uint32
assert c.cast(lib.htond, c.c_void_p).value == c.cast(lib.ntohd, c.c_void_p).value
for i in range(4):
    for octet in range(256):
        parts = [192, 0, 2, 1]
        parts[i] = octet
        buf = c.create_string_buffer(".".join(f"{n:03}" for n in parts).encode())
        original = buf.raw
        value = parse(buf)
        assert original == buf.raw
        assert value == int.from_bytes(bytes(parts), "big")
        assert reverse(value) == int.from_bytes(bytes(parts), "little")
        assert reverse(reverse(value)) == value
    for bad in ["", "256", "1234", "-1", "a", "+9", "2 "]:
        parts = ["100"] * 4
        parts[i] = bad
        assert parse(".".join(parts).encode()) == -1
assert parse(b"255.255.255.255") == 0xffffffff
assert parse(b"0.0.0.0") == 0
print("1024 octet positions, malformed groups and inverse byte order passed")
