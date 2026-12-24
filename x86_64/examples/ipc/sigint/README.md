# Interrupt a line read

This 28 August 2014 GNU GPL v3 subtree example follows [Beej's signal
guide](http://beej.us/guide/bgipc/output/html/multipage/signals.html#catchsig).
Use `make` and `build/release/sigint`. Press Ctrl-C at the prompt, then
type a line. Each interrupt prints a notice. Terminal line discipline
can discard text typed before Ctrl-C.

The [Linux action wrapper](../../../lib/ipc/install_signal.s) passes the
eight-byte kernel signal mask size in R10. SA_RESTART resumes a blocked
read after rt_sigreturn. Byte-wise echo follows the subtree and staging
examples. Input retains at most 199 bytes and a newline, draining any
surplus to newline or EOF. Empty EOF produces just the prompt.

`make test-all` checks both modes with seven boundary cases and sends two
interrupts to a private subprocess with a partially supplied line.
`make MODE=debug callgrind` profiles the ordinary input path.
