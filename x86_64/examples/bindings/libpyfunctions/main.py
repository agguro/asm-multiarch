"""Print the original ten examples with four-character fields."""
import sys
from functions import load_square

if __name__ == "__main__":
    square = load_square(*sys.argv[1:])
    for value in range(1, 11):
        print(f"{square(value):4}")
