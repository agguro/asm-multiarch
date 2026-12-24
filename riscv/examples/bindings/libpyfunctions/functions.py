"""Typed ctypes wrapper for the example's versioned shared object."""
import ctypes
from pathlib import Path


def load_square(mode="release", variant="got"):
    if mode not in ("release", "debug") or variant not in ("got", "staging"):
        raise ValueError("unknown build selection")
    path = Path(__file__).resolve().parent / "build" / mode / variant / "libpyfunctions.so.1.0.0"
    function = ctypes.CDLL(str(path)).square
    function.argtypes = [ctypes.c_uint64]
    function.restype = ctypes.c_uint64
    return function


def square(a):
    return load_square()(a)
