# Extract a DOCX container

Build with `make`. From a disposable directory containing a trusted
synthetic testdoc.docx run `build/release/unzip_docx_hack`. DOCX uses a ZIP
container. The command `unzip testdoc.docx -d testdoc.docx-unzip` extracts
its contents without interpreting Office XML. Use a fresh destination.

The subtree and staging forms supply a short argv[0], separate NULL
terminators and wait4(-1). The [launcher](../launch.inc) retains all
three details and propagates child failures. `make test-all` checks
release and DWARF ELF files, strace arguments and fork failure, missing
and malformed input and a synthetic word/document.xml in the target directory.
