"""Round-trip synthetic octets with guards on both destinations."""
import ctypes as c
import sys

library = c.CDLL(sys.argv[1])
parse, display = library.parse_bdaddr, library.format_bdaddr
parse.argtypes = display.argtypes = [c.c_void_p, c.c_void_p]
parse.restype = c.c_int
display.restype = None
binary = c.create_string_buffer(8)
text = c.create_string_buffer(20)
for position in range(6):
    for value in range(256):
        octets = bytearray(range(6))
        octets[position] = value
        source = octets.hex(":").encode()
        binary.raw = b"!"*8
        text.raw = b"!"*20
        assert parse(c.byref(binary, 1), source) == 0
        assert binary.raw == b"!" + octets[::-1] + b"!"
        display(c.byref(text, 1), c.byref(binary, 1))
        assert text.raw == b"!" + source.upper() + b"\0!"
for bad in (b"", source[:-1], source+b"A", source.replace(b":", b"-"), b"G"+source[1:]):
    assert parse(c.byref(binary, 1), bad) == -1
print(sys.argv[1], "1536 guarded address round trips and five malformed strings passed")
