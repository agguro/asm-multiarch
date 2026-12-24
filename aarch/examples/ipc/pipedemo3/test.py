from pathlib import Path
import sys
sys.path.insert(0, "..")
from pipe_test import check

message = ("One of the fundamental features that makes Linux and other Unices useful is the 'pipe'."
           "Pipes allow separate processes to communicate without having been designed explicitly "
           "to work together. This allows tools quite narrow in their function to be combined in complex ways.")
counted = Path(sys.argv[1]).parent.name == "counted"
width = 8 if counted else 40
rows = []
for i in range(0, len(message), width):
    block = message[i:i+width]
    rows.append(f"{len(block)} chars | {block} | received by child" if counted else block)
rows.append("Child finished")
check(("\n".join(rows) + ("\n" if counted else "\n\n")).encode(), b"pipe error", b"Child failed\n")
