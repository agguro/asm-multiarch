"""Compare the processor vendor to Linux, without retaining CPU details."""
import subprocess
import sys

with open("/proc/cpuinfo", "rb") as info:
    vendor = next(line.split(b":", 1)[1].strip()
                  for line in info if line.startswith(b"vendor_id"))
assert len(vendor) == 12
assert subprocess.check_output([sys.argv[1]], timeout=1) == (
    b"The processor Vendor ID is '" + vendor + b"'\n")
with open("/dev/full", "wb") as full:
    assert subprocess.run([sys.argv[1]], stdout=full, timeout=1).returncode == 1
