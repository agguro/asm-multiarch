# System V message queue peers

Run `make test-all` for bounded release and DWARF tests. For manual use,
build with `make`, then use build/release/kirk as the common working
directory in two terminals. Start `./kirk` first and `../spock/spock`
second. Send lines of at most 200 bytes. Wait for the quoted messages
before sending EOF to kirk. EOF immediately removes the queue, including
any unread messages. Avoid forcibly terminating the sender because System V
queues outlive their creator.

The subtree and staging programs use [Beej's queue example](http://beej.us/guide/bgipc/output/html/multipage/mq.html).
The shared [key routine](../../../lib/ipc/ipc_key.s) combines the low
inode and device bits with project byte B from the original common.inc
and closes the metadata descriptor. Keys can collide, so the sender
requires exclusive creation with permissions 0600. The receiver opens
the same key. Both use the text length alone for msgsnd and msgrcv.
The leading eight-byte message type is separate. This corrects the
original extra eight bytes and permits full-length messages.

Tests compare the key against libc ftok in a private directory, check
exclusive creation, blank and binary payloads, the capacity limit and
queue removal. A blocked receiver reports Identifier removed on stderr
and exits successfully when the sender finishes.
