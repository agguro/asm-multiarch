# Recursively archive example/

The 2023 agguro subtree and staging sources run
`/usr/bin/zip -r example.zip example/`. The shared launcher keeps the
absolute argv[0], separate vector terminators and process-group wait.
It reports execve failure and returns 127 if zip is missing.

Build with `make` and run `build/release/zip` only from a disposable
directory containing synthetic files in example/ and no existing archive.
`make test-all` checks both builds with strace, including argv, environment,
wait selector and a fork failure. This host lacks /usr/bin/zip. The tests
verify the failed execve path here. On a host with Info-ZIP zip installed
the same tests check the created archive and nested binary file with zipfile.
