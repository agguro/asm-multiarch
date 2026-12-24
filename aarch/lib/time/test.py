"""Match the x86_64 calendar oracle across binary and decimal representations."""
import calendar
import struct
import subprocess
import sys
import tempfile

qemu, root, binary = sys.argv[1:]
run = [qemu, "-L", root, binary]
cases = []
for m in range(1, 13):
    length = calendar.monthrange(2023, m)[1]
    shift = (m-3) % 12 + 1
    for i, result in enumerate([length, length, (m-1)//3+1, (m-1)//4+1,
                                (m-1)//6+1, shift, shift]):
        cases.append((i, m, result))
for day in range(1, 8):
    cases.append((7, day, day in (6, 7)))
for year in [*range(10000), 2**32, 2**63, 2**64-16, 2**64-1]:
    for i in range(8, 13 if year < 10000 else 11):
        cases.append((i, year if i < 11 else int(str(year), 16), calendar.isleap(year)))
with tempfile.TemporaryFile() as records:
    for index, arg, _ in cases:
        records.write(struct.pack("<QQ", index, arg))
    records.seek(0)
    out = subprocess.check_output(run, stdin=records, timeout=5)
assert len(out) == 8*len(cases)
for case, (actual,) in zip(cases, struct.iter_unpack("<Q", out)):
    assert actual == case[2], (case, actual)
for bad in (b"x", struct.pack("<QQ", 13, 0)):
    assert subprocess.run(run, input=bad, timeout=3).returncode == 1
print(binary, len(cases), "calendar checks and two malformed records passed")
