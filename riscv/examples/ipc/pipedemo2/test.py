import sys
sys.path.insert(0, "..")
from pipe_test import check

check(b"Parent received: \nhello #1\nhello #2\nhello #3\n", b"pipe call error")
