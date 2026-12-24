"""Validate the shared object API and both binding policies."""
from pathlib import Path
import subprocess
import sys

directory = Path(sys.argv[1]).resolve()
binary = directory / "libshared.so.1.0.0"
first = b"sharedlib version 1.0.0.0 by agguro residing in .data section of program\n"
second = b"sharedlib version 1.0.0.0 by agguro residing in .rodata section of library\n"
for name in ("shared.so", "libshared.so", "libshared.so.1", "libshared.so.1.0"):
    link = directory / name
    assert link.is_symlink() and link.resolve(strict=True) == binary
dynamic = subprocess.check_output([sys.argv[5]+"readelf", "-dW", binary], text=True)
assert ("(SYMBOLIC)" in dynamic) == (directory.name == "symbolic")
assert dynamic.count("(NEEDED)") == 2
assert "[libc.so.6]" in dynamic and f"[{sys.argv[4]}]" in dynamic
reloc = subprocess.check_output([sys.argv[5]+"readelf", "-rW", binary], text=True)
assert reloc.count("glib_major_version") == 2
assert ("versionstring1" in reloc) == (directory.name == "default")
run = subprocess.run([sys.argv[2], "-L", sys.argv[3], "-E", f"LD_LIBRARY_PATH={directory}",
                      directory/"probe"], env={}, check=True, capture_output=True, timeout=3)
assert run.stdout == first + second + b"100%\n" and not run.stderr
print(directory.name, "version paths, binding, links, literal percent and strings passed")
