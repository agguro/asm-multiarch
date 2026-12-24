"""Use the PIE entry and object offsets to inspect even the stripped executable."""
from pathlib import Path
import subprocess
import sys

binary = Path(sys.argv[1])
run = subprocess.run([binary], check=True, capture_output=True, timeout=2)
assert not run.stdout and not run.stderr
symbols = subprocess.check_output(["nm", binary.with_name("main.o")], text=True)
offsets = {name: int(value, 16) for value, kind, name in
           (line.split() for line in symbols.splitlines()) if kind in ("t", "T")}

for data in [None, [], [-7], [-8, -8], [-32768, 0, 32767], [31, 5, -12, -1]]:
    commands = [
        "starti",
        'python gdb.execute("set $entry=" + next(line.split()[-1] for line in '
        'gdb.execute("info auxv", to_string=True).splitlines() if "AT_ENTRY" in line))',
        f"break *($entry+{offsets['scan']})",
        f"break *($entry+{offsets['result']})",
        "continue",
    ]
    if data is not None:
        commands.append(f"set $rbx={2 * len(data)}")
        # Stop just after the RIP-relative LEA to obtain the relocated list.
        if data:
            commands.extend([f"tbreak *($entry+{offsets['list_ready']})", "continue"])
            commands.extend(f"set {{short}}($rsi+{2*i})={word}" for i, word in enumerate(data))
    commands.extend(["continue", 'printf "bounds=%d,%d\\n", (short)$ax, (short)$bx', "continue"])
    probe = subprocess.run(["gdb", "-nx", "-q", "-batch",
                            *(item for cmd in commands for item in ("-ex", cmd)),
                            "--args", binary], capture_output=True, text=True, timeout=8, check=True)
    low, high = (12, 89) if data is None else (min(data, default=0), max(data, default=0))
    assert f"bounds={low},{high}\n" in probe.stdout, (probe.stdout, probe.stderr)
print(binary, "silent exit and six signed word scans passed")
