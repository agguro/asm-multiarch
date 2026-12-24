import sys
sys.path.insert(0, "..")
from exec_test import binary, check

config = binary.parent.name
name = "./arguments" if config == "staging" else "arguments"
count, space = (2, "") if config == "archive" else (3, " ")
check(f"argc        : {count}\nProgramname : {name}\nargv[]      : hello world{space}\n".encode())
