# Extract example.zip

Only run `build/release/unzip` in a disposable directory with a trusted
synthetic example.zip. The retained `/usr/bin/unzip -o example.zip`
**overwrites existing files**. Build with `make` or `make debug`.

The 2023 agguro subtree source and staging conversion share the last
argv pointer with the empty environment. The PIE constructs these pointers
on the stack and keeps wait4(0) for the child's process group. The shared
launcher retries interrupted waits and returns the child's status, 127 on
failed execve or 1 on fork or wait failure.

`make test-all` checks both builds with Python zipfile, strace and Info-ZIP.
It exercises missing and malformed inputs, binary overwrite, exact argv,
empty environment, wait selection and an injected fork failure.
