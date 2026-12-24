import subprocess
import sys
sys.path.insert(0, "..")
from exec_test import binary, check

site = b"http://www.agguro.be" if binary.parent.name == "subtree" else b"https://www.linuxnasm.be"
check(b"firefox -new-tab\0" + site + b"\0")
probe = binary.with_name("browser-probe")
for env in ({}, {"DISPLAY": ":1"}, {"DISPLAY": ":0", "PATH": "/usr/bin", "OTHER": "x"}):
    result = subprocess.run([probe, "test"], env=env, capture_output=True, timeout=2)
    assert result.returncode == 1 and not result.stdout
