"""Compare the integer and floating views of an identical word."""
import ctypes as c
from pathlib import Path
import sys

binary = Path(sys.argv[1])
lib = c.CDLL(str(binary.resolve()))
lib.init_entropy.argtypes = [c.c_uint64]
lib.init_entropy.restype = c.c_uint64
for name, dtype in [("_do_math", c.c_uint64), ("get_random_int64", c.c_uint64),
                    ("get_random_int32", c.c_uint32), ("get_random_float32", c.c_float),
                    ("get_random_float64", c.c_double)]:
    function = getattr(lib, name)
    function.argtypes = []
    function.restype = dtype
words = [0xdeadbeefcafebabe]
if binary.name == "external.so":
    lib.set_word.argtypes = [c.c_uint64]
    lib.set_word.restype = None
    words += [0, 1, 2**23-1, 2**23, 2**52-1, 2**52, 2**63, 2**64-1]
for seed in [42, 0, 2**64-1]:
    result = lib.init_entropy(seed)
    assert not seed or result == seed
    for word in words:
        if binary.name == "external.so":
            lib.set_word(word)
        assert lib._do_math() == lib.get_random_int64() == word
        assert lib.get_random_int32() == word >> 32
        assert lib.get_random_float32() == word % 2**23 / 2**23
        assert lib.get_random_float64() == word % 2**52 / 2**52
print(binary, "all scalar views passed")
