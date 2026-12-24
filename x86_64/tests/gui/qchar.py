"""Check the UTF-16 unit API, including unaligned input."""
import ctypes as c
import sys

module = c.CDLL(sys.argv[1])
module.getunicode.argtypes = [c.c_void_p]
module.getunicode.restype = c.c_uint64
module.setunicode.argtypes = []
module.setunicode.restype = c.c_uint16
data = (c.c_uint8 * 4)(0x55, 0, 0, 0xaa)
for value in range(65536):
    data[1], data[2] = value & 255, value >> 8
    assert module.getunicode(c.byref(data, 1)) == value
    assert bytes(data) == b"\x55" + value.to_bytes(2, "little") + b"\xaa"
assert module.setunicode() == ord("G")
