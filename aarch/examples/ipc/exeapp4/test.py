import subprocess
import sys
sys.path.insert(0, "..")
from exec_test import binary, check, command

site = b"http://www.agguro.be" if binary.parent.name == "subtree" else b"https://www.linuxnasm.be"
check("browser-probe", ["firefox -new-tab", site.decode()], ["DISPLAY=:0", "PATH=/usr/bin"],
      b"firefox -new-tab\0" + site + b"\0")
probe = binary.with_name("browser-probe")
for env in ({}, {"DISPLAY": ":1"}, {"DISPLAY": ":0", "PATH": "/usr/bin", "OTHER": "x"}):
    result = subprocess.run([*command, "-0", "probe", probe, "test"], env=env, capture_output=True, timeout=2)
    assert result.returncode == 1 and not result.stdout
for env in ({"DISPLAY": ":0", "PATH": "/usr/bin"}, {"PATH": "/usr/bin", "DISPLAY": ":0"}):
    result = subprocess.run([*command, "-0", "probe", probe, "test"], env=env,
                            capture_output=True, timeout=2, check=True)
    assert result.stdout == b"probe\0test\0" and not result.stderr
