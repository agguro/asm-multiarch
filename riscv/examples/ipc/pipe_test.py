"""Bound execution and exercise pipe allocation and output failures."""
import resource
import subprocess
import sys


def limit_descriptors():
    resource.setrlimit(resource.RLIMIT_NOFILE, (4, 4))


def check(expected, error, failure=b""):
    binary = [sys.argv[2], "-L", sys.argv[3], sys.argv[1]]
    result = subprocess.run(binary, env={}, capture_output=True, timeout=2, check=True)
    assert not result.stderr
    if callable(expected):
        expected(result.stdout)
    else:
        assert result.stdout == expected
    result = subprocess.run(binary, env={}, capture_output=True, timeout=2, preexec_fn=limit_descriptors)
    assert result.returncode == 1 and result.stderr == error and not result.stdout
    with open("/dev/full", "wb") as stream:
        result = subprocess.run(binary, env={}, stdout=stream, stderr=subprocess.PIPE, timeout=2)
        assert result.returncode == 1 and result.stderr == failure
    print(binary, "messages, descriptor exhaustion and output failure passed")
