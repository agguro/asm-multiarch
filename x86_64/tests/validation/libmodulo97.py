"""Exercise both exported spellings through the archive and shared object."""
import ctypes as c
from pathlib import Path
import sys

path = Path(sys.argv[1]).resolve()
bridge = c.CDLL(str(path.with_name("probe.so")))
probe = bridge.probe
word = c.c_uint64
probe.argtypes = [word, c.c_void_p, c.c_void_p, c.POINTER(word)]
probe.restype = word
state = (word * 4)()
calls = 0


def invoke(name, number, data=None):
    global calls
    pointer = c.cast(data, c.c_void_p).value if data is not None else None
    result = probe(number, pointer, getattr(lib, "modulo97." + name), state)
    calls += 1
    assert state[3] == 12345
    if data is not None:
        assert (state[1], state[2]) == (number, pointer)
    return result, state[0]


for lib in (bridge, c.CDLL(str(path))):
    for name in ("calculate", "check", "parseNumber", "checkLength"):
        original = getattr(lib, "modulo97." + name)
        alias = getattr(lib, "Modulo97." + name[0].upper() + name[1:])
        assert c.cast(original, c.c_void_p).value == c.cast(alias, c.c_void_p).value
    for n in (0, 20, 21, 2**64 - 1):
        assert invoke("parseNumber", n) == (1, 1)
    for n in range(1, 20):
        data = b"9" * n
        assert invoke("parseNumber", n, data) == (int(data), 0)
        for size in (n - 1, n, n + 1):
            assert invoke("checkLength", size, data) == (n, size != n)
        for i in range(n):
            for bad in (b"/", b":", b"\0", b"\xff"):
                assert invoke("parseNumber", n, data[:i]+bad+data[i+1:]) == (i+1, 1)
    assert invoke("checkLength", 0, b"") == (0, 0)
    assert invoke("parseNumber", 10, b"0123456789") == (123456789, 0)
    for n in [*range(9700), 2**63, 2**64 - 1]:
        assert invoke("calculate", n)[0] == n % 97
        assert invoke("check", n)[1] == (n // 100 % 97 != n % 100)
print(path, calls, "archive and shared calls passed")
