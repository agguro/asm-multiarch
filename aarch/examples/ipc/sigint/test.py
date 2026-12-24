import select
import signal
import subprocess
import sys

binary = [sys.argv[2], "-L", sys.argv[3], sys.argv[1]]
prompt = b"Enter a string:\n"
for line in [b"", b"\n", b"no LF", b"abc\ndef", b"x"*199+b"\n", b"y"*500, b"z"*501+b"\n"]:
    result = subprocess.run(binary, env={}, input=line, capture_output=True, timeout=1, check=True)
    expected = prompt + (b"You entered: " + line.split(b"\n")[0][:199] + b"\n" if line else b"")
    assert result.stdout == expected and not result.stderr
p = subprocess.Popen(binary, env={}, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                     start_new_session=True, bufsize=0)
try:
    def read(n):
        assert select.select([p.stdout], [], [], 1)[0]
        return p.stdout.read(n)
    assert read(len(prompt)) == prompt
    p.stdin.write(b"ab")
    for _ in range(2):
        p.send_signal(signal.SIGINT)
        assert read(15) == b"\nAhhh! SIGINT!\n"
    assert p.communicate(b"c\n", timeout=1)[0] == b"You entered: abc\n"
    assert p.returncode == 0
finally:
    if p.poll() is None:
        p.kill()
    p.wait()
print(binary, "seven line boundaries and two SIGINT deliveries passed")
