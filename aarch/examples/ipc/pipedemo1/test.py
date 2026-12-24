import sys
sys.path.insert(0, "..")
from pipe_test import check

check(b"hello #1\nhello #2\nhello #3\n", b"pipe error")
