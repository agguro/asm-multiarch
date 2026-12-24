# Finish a loop with SIGUSR1

This 28 August 2014 GNU GPL v3 subtree example follows [Beej's signal
guide](http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig).
Use `make test-all` for a bounded demonstration. Each test starts its own
process, verifies its PID, stops it with SIGSTOP, observes the wait status,
resumes it with SIGCONT and sends SIGUSR1 after another report. It also
checks failed output. `make MODE=debug callgrind` profiles the signal run.

Running `build/release/sigusr` directly prints once per second until SIGUSR1.
The [PID formatter](../../../lib/ipc/decimal_line.s) keeps the subtree and
staging rotate-through-carry conversion. The [action wrapper](../../../lib/ipc/install_signal.s)
supplies an eight-byte kernel signal mask. The handler sets just one byte.
Even with SA_RESTART, nanosleep can return EINTR, so the loop checks
the flag after interruption and writes the completion message itself.
