"""Check permutation invariants and exact fixed-tick choices."""
import ctypes as c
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


flags = [set(line.split()) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
for suffix in ('', '-dev', '-fixed'):
    if suffix != '-fixed' and not (flags and all('tsc' in f for f in flags)):
        print('HARDWARE_REQUIRED TSC')
        continue
    module = c.CDLL(str(Path('build/shuffle' + suffix + '.so').resolve()))
    for name in ('fisher_yates', 'sattolo', 'merge'):
        fn = getattr(module, name + '_shuffle')
        fn.argtypes = [c.c_void_p, c.c_size_t]
        fn.restype = None
        fn(None, 0)
        sizes = [0, 1, 2, 17] if 'smoke' in sys.argv else [*range(257), 257, 513, 4096]
        for n in sizes:
            data = bytes(i % 256 for i in range(n))
            buf = c.create_string_buffer(b'left!' + data + b'right')
            fn(c.addressof(buf) + 5, n)
            result = buf.raw[5:5+n]
            if buf.raw != b'left!' + result + b'right\0' or sorted(result) != sorted(data):
                raise AssertionError((name, n))
            if suffix == '-fixed' and result != bytes(reference(name, list(data))):
                raise AssertionError((name, n, 'fixed'))
            if name == 'sattolo' and 1 < n <= 256:
                pos = 0
                seen = set()
                while pos not in seen:
                    seen.add(pos)
                    pos = result[pos]
                if pos != 0 or len(seen) != n:
                    raise AssertionError(('cycle', n))
        print(fn.__name__ + suffix, len(sizes) + 1, 'passed')
