import subprocess
import sys
sys.path.insert(0, "..")
from exec_test import binary, check

check("test.sh", ["test.sh"], ["TESTVAR=123456"], b"value of TESTVAR as defined in ./exeapp3 is 123456\n")
direct = subprocess.check_output([binary.with_name("test.sh")], env={}, timeout=2)
assert direct == b"TESTVAR is not defined, you should run this script with ./exeapp3\n"
