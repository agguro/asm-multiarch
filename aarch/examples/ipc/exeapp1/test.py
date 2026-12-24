import sys
sys.path.insert(0, "..")
from exec_test import binary, check

check("hello", ["hello"] if binary.parent.name == "named" else [], [], b"Hello world!\n")
