# Three binary counters

Run `make` and `build/release/forkdemo` in an ANSI terminal. It clears the
display, hides the cursor for about 30 seconds, then restores it. Use
`printf '\033[?25h'` if interrupted. Pass `-f` to shorten all intervals by
a factor of 500. The sequence lengths stay the same.

The archive, review, staging and tui forkdemo code all fork twice in the
parent. The children are siblings. Each process owns a private copy of its
row and caches its decimal PID once using backward STOSB. The process
records now hold the text, iteration count and both delays directly.
A single counter function replaces the three identical indirect targets.
XOR toggles the ASCII digit while keeping the rest of the line intact.

| Row | Updates | Seconds per update |
| --- | ---: | ---: |
| Parent | 15 | 1 |
| Child1 | 21 | 0.5 |
| Child2 | 15 | 2 |

The parent reaps both children with [wait_child](../../../lib/ipc/wait_child.s)
before printing the final message. Errors give status 1. Run `make test-all`
for fast release and DWARF tests, `make full` for normal timing or
`make MODE=debug callgrind` for per-process profiles. Tests capture output,
check each PID independently and allow arbitrary scheduling between rows.
