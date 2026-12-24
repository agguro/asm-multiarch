"""Check permutation invariants and exact fixed-tick choices."""
import struct
import subprocess
import tempfile
from pathlib import Path
import sys


def reference(name, data):
    if len(data) < 2:
        return data
    if name == 'merge':
        mid = len(data) // 2
        data = reference(name, data[:mid]) + reference(name, data[mid:])
    for i in reversed(range(0 if name == 'merge' else 1, len(data))):
        j = mid if name == 'merge' else 123 % (i + (name == 'fisher_yates'))
        data[i], data[j] = data[j], data[i]
    return data


qemu, root, out = sys.argv[1:]
sizes = [*range(257), 257, 513, 4096]
for mode in ('live', 'fixed-probe'):
    run = [qemu, '-L', root, Path(out) / mode]
    for index, name in enumerate(('fisher_yates', 'sattolo', 'merge')):
        with tempfile.TemporaryFile() as records:
            for n in sizes:
                data = bytes(i % 256 for i in range(n))
                records.write(struct.pack('<QQ', index, n) + b'left!' + data + b'right')
            records.seek(0)
            output = subprocess.check_output(run, stdin=records, timeout=5)
        offset = 0
        for n in sizes:
            data = bytes(i % 256 for i in range(n))
            buf = output[offset:offset+10+n]
            offset += n+10
            result = buf[5:-5]
            assert buf == b'left!' + result + b'right' and sorted(result) == sorted(data)
            if mode == 'fixed-probe':
                assert result == bytes(reference(name, list(data))), (name, n)
            if name == 'sattolo' and 1 < n <= 256:
                pos = 0
                seen = set()
                while pos not in seen:
                    seen.add(pos)
                    pos = result[pos]
                assert pos == 0 and len(seen) == n
        assert offset == len(output)
        print(mode, name, len(sizes), 'guarded records and null call passed')
    for bad in (b'x', struct.pack('<QQ', 3, 0), struct.pack('<QQ', 0, 4097)):
        assert subprocess.run(run, input=bad, timeout=3).returncode == 1
