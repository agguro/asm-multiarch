"""Independent ASCII oracle and page-boundary fixtures for the selected ISA."""
import ctypes as c
import mmap
from pathlib import Path
import sys

flags = [set(line.split()[2:]) for line in Path('/proc/cpuinfo').read_text().splitlines()
         if line.startswith('flags')]
available = set.intersection(*flags) if flags else set()
requirements = {'legacy': set(), 'gpr': set(), 'branch': set(), 'xmm': {'sse2'},
                'ymm': {'avx2'}, 'zmm': {'avx512f', 'avx512bw'}}
selection = sys.argv[1]
# The SKX emulator supplies these features without changing /proc/cpuinfo.
if selection == "zmm" and sys.argv[3:] == ["--sde-skx"]:
    available = requirements["zmm"]
if selection != 'all' and selection not in requirements:
    sys.exit('choose all, legacy, branch, gpr, xmm, ymm or zmm')

module = c.CDLL(str(Path(sys.argv[2]).resolve()))
probe = c.CDLL(str(Path('build/case_probe.so').resolve())).case_probe
probe.argtypes = [c.c_void_p, c.c_void_p, c.c_int]
probe.restype = c.c_int
page = mmap.PAGESIZE
region = mmap.mmap(-1, page * 2)
start = c.addressof(c.c_char.from_buffer(region))
protect = c.CDLL(None).mprotect
protect.argtypes = [c.c_void_p, c.c_size_t, c.c_int]
if protect(start + page, page, 0):
    sys.exit('failed to protect the guard page')


def check(function, legacy, offset, data, expected):
    address = start + offset
    tail = min(64, page - offset - len(data) - 1)
    before = b'Z' * 64
    after = b'\0' + b'aZ' * (tail // 2) + b'A' * (tail % 2)
    raw = before + data + after
    region[offset-64:offset-64+len(raw)] = raw
    if probe(address, function, legacy):
        raise AssertionError((function.__name__, 'ABI', offset, len(data)))
    if region[offset-64:offset-64+len(raw)] != before + expected + after:
        raise AssertionError((function.__name__, 'data', offset, len(data)))


for family, needs in requirements.items():
    if selection not in ('all', family):
        continue
    if not needs <= available:
        print('HARDWARE_REQUIRED', family, sorted(needs - available))
        if selection != 'all':
            sys.exit(1)
        continue
    for name, reference in [('toupper', bytes.upper), ('tolower', bytes.lower),
                            ('switchcase', bytes.swapcase)]:
        if family == 'branch' and name != 'switchcase':
            continue
        legacy = family == 'legacy'
        function = getattr(module, name if legacy else name + '_' + family)
        count = 0
        for n in [*range(130), 255, 256, 511]:
            data = (bytes(range(1, 256)) * 3)[:n]
            expected = reference(data)
            for offset in [*range(64, 128), page - n - 1]:
                check(function, legacy, offset, data, expected)
                count += 1
        print(function.__name__, count, 'passed')
