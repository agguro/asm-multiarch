# A script with its own environment

Run `make` and `build/release/exeapp3`. The program passes exactly one
environment entry, TESTVAR=123456, to the script beside the launcher.
Compare `env -i build/release/test.sh` to see the missing-variable branch.

The archive and review specify the variable and script name. The subtree
and staging also supply the Bash script. Here it uses built-in expansion
and printf so it needs no external printenv. Only the installed build copy
is marked executable. Keep it with the launcher, which resolves its path
via /proc/self/exe and propagates the child's status.

`make test-all` checks both builds with a conflicting synthetic variable,
a missing script and direct invocation. `make MODE=debug callgrind`
profiles the launcher.
