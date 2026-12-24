"""Use only a private PTY; no changes to the caller's terminal."""
import fcntl
import os
import select
import struct
import subprocess
import sys
import termios
import tty

binary = sys.argv[1]
master, slave = os.openpty()
try:
    tty.setraw(slave)
    for fields in [(24, 80, 0, 0), (0, 1, 2560, 65535), (5120, 99, 100, 10000)]:
        fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("4H", *fields))
        subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], stdout=slave, timeout=3, check=True)
        data = b""
        while select.select([master], [], [], 0.05)[0]:
            data += os.read(master, 1024)
        assert data == b"rows    : %d\ncolumns : %d\nxpixels : %d\nypixels : %d\n" % fields
finally:
    os.close(slave)
    os.close(master)
run = subprocess.run([sys.argv[2], "-L", sys.argv[3], binary], capture_output=True, timeout=3)
assert run.returncode == 1 and not run.stdout
print(binary, "three private PTY sizes and pipe failure passed")
