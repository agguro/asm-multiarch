"""Validate the shared object API and both binding policies."""
import ctypes as c
from pathlib import Path
import subprocess
import sys

directory = Path(sys.argv[1]).resolve()
binary = directory / "libshared.so.1.0.0"
first = b"sharedlib version 1.0.0.0 by agguro residing in .data section of program\n"
second = b"sharedlib version 1.0.0.0 by agguro residing in .rodata section of library\n"
if len(sys.argv) == 2:
    for name in ("shared.so", "libshared.so", "libshared.so.1", "libshared.so.1.0"):
        link = directory / name
        assert link.is_symlink() and link.resolve(strict=True) == binary
    dynamic = subprocess.check_output(["readelf", "-dW", binary], text=True)
    assert ("(SYMBOLIC)" in dynamic) == (directory.name == "symbolic")
    assert dynamic.count("(NEEDED)") == 2
    assert "[libc.so.6]" in dynamic and "[libglib-2.0.so.0]" in dynamic
    reloc = subprocess.check_output(["readelf", "-rW", binary], text=True)
    assert reloc.count("glib_major_version") == 2
    assert ("versionstring1" in reloc) == (directory.name == "default")
    run = subprocess.run([sys.executable, "-E", __file__, directory, "child"],
                         check=True, capture_output=True, timeout=2)
    assert run.stdout == first + second + b"100%\n" and not run.stderr
else:
    lib = c.CDLL(str(binary))
    major = c.c_uint.in_dll(c.CDLL("libglib-2.0.so.0"), "glib_major_version").value
    lib.getversion.restype = c.c_uint64
    assert lib.getversion() == major and major > 0
    data = (c.c_char * (len(first) + 1)).in_dll(lib, "versionstring1")
    for number, expected in enumerate((first, second), 1):
        get = getattr(lib, f"getversionstring{number}")
        get.restype = c.c_void_p
        assert c.string_at(get()) == expected
        assert (get() == c.addressof(data)) == (number == 1)
        assert getattr(lib, f"printversionstring{number}")() == len(expected)
    data.value = b"100%\n"
    assert c.string_at(lib.getversionstring1()) == data.value
    assert lib.printversionstring1() == len(data.value)
