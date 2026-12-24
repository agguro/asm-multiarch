# Three raw Linux threads

Run `make test-all` for release and DWARF tests. A direct run prints
100,000 colored lines. Use `build/release/threads | wc -l` to count them.
The tests also require all three complete greetings in arbitrary order
and a failing status when output fails.

The archive, subtree, review and staging copies follow [Raw Linux Threads
via System Calls](http://nullprogram.com/blog/2015/05/15/). Each clone
uses a new 4 MiB anonymous stack with a synthetic return address.
The same RET returns to the caller in the original thread and enters
the greeting loop in the new thread. There is no separate TLS or libc.
Mappings live until the process exits.

Each thread reserves its first line and waits for all three arrivals.
LOCK XADD decrements the remaining shared budget. Its flags describe
the new value, so a nonnegative result permits one more line. SYS_exit
ends one thread. Allocation, clone or returned output errors instead
terminate the entire group, including peers waiting at the barrier.
