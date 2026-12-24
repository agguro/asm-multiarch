"""Run only with the embedded fixtures and a disposable home."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory() as work:
    for _ in range(5):
        result = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], cwd=work, timeout=3, check=True,
                                env=dict(HOME=work, LD_LIBRARY_PATH=str(binary.parent), LD_BIND_NOW="1", G_DEBUG="fatal-warnings"),
                                capture_output=True, text=True)
        assert not result.stderr, result.stderr
        import re
        addresses = re.findall(r"found at (0x[0-9a-f]+)\.", result.stdout)
        assert len(set(addresses)) == 2 and all(int(a, 16) for a in addresses)
        actual = re.sub(r"0x[0-9a-f]+", "PTR", result.stdout)
        names = "Amy Joe Fred Mary Susie Frank Wilma Zoe".split()
        def section(title, order):
            return title + "\n" + "-" * len(title) + "\n" + "".join(n + " \n" for n in order)
        expected = section("original list", names)
        expected += ("\nlooking up Mike : not found.\nlooking up Mary : found at PTR.\n"
                     "looking up Fred : found at PTR.\nlooking up Tyler : not found.\n")
        expected += "\n" + section("reversing list", reversed(names))
        expected += "\n" + section("sorted list", sorted(names))
        expected += "\n" + section("reverse sorted list", sorted(names, reverse=True))
        assert actual == expected, actual
