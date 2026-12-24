"""Call the AArch64 shared object through a target PIE under QEMU user."""
from pathlib import Path
import random
import struct
import subprocess
import sys
import tempfile

directory = Path(sys.argv[1]).resolve()
qemu, sysroot = sys.argv[2:]
binary = directory / 'libpyfunctions.so.1.0.0'
for suffix in ('', '.1', '.1.0'):
    link = directory / ('libpyfunctions.so' + suffix)
    if not link.is_symlink() or link.readlink() != Path(binary.name):
        sys.exit(f'incorrect version link {link}')

rng = random.Random(42)
samples = [0, 1, -1, 65536, 2**32 - 1, 2**32, 2**32 + 3, -(2**63), 2**63 - 1, 2**64 - 1]
samples.extend(rng.getrandbits(64) for _ in range(4096))
samples.extend(range(1, 11))
with tempfile.TemporaryFile() as stream:
    for value in samples:
        stream.write(struct.pack('<Q', value % (1 << 64)))
    stream.seek(0)
    actual = subprocess.check_output([qemu, '-L', sysroot, '-E', f'LD_LIBRARY_PATH={directory}',
                                      directory / 'probe'], stdin=stream, timeout=5)
for value, (result,) in zip(samples, struct.iter_unpack('<Q', actual), strict=True):
    if result != value * value % (1 << 64):
        sys.exit(f'unexpected square for {value}')
print(directory.name, len(samples), 'dynamic calls and version links passed')
