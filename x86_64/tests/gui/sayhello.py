"""Check the returned pointer, complete archive payload and lifetime."""
import ctypes as c
import sys

module = c.CDLL(sys.argv[1])
module.sayhello.argtypes = []
module.sayhello.restype = c.c_void_p
address = module.sayhello()
assert address and address % 2 == 0
expected = "Hello from Nasm.".encode("utf-16le") + bytes(3)
assert c.string_at(address, len(expected)) == expected
assert module.sayhello() == address
with open("/proc/self/maps", encoding="utf-8") as maps:
    for row in maps:
        span, permissions, *_ = row.split()
        lo, hi = (int(value, 16) for value in span.split("-"))
        if lo <= address and address + len(expected) <= hi:
            assert permissions[:3] == "r--", permissions
            break
    else:
        raise AssertionError("greeting outside mapped storage")
