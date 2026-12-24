# Encode Hamming words

Agguro's 2012 example in
`nasm-archive/examples/error-checking-correcting/hammingcode.asm`
cites [Hamming codes](http://users.cis.fiu.edu/~downeyt/cop3402/hamming.html).
Like [the x86_64 implementation](../../../../x86_64/examples/ecc/hammingcode/README.md),
the AArch64 version encodes only.

[hamming84](../../../lib/ecc/hamming.s) takes the low nibble of w0 and
returns an extended byte in w0. Scratch registers are w1 through w7 and
NZCV. Count from one at the left. Reserve positions 1, 2 and 4 and shift
data into 3, 5, 6 and 7. Starting at each check position p, take p bits
then skip p, XORing the selected bits to compute an even parity check.
Append overall parity at bit zero. The minimum distances of three and
four permit single-error correction, with double-error detection for
the extended word.

Use GNU cross binutils with `make`, then
`qemu-aarch64 -L /usr/aarch64-linux-gnu build/release/default/hammingcode`.
Expect 1011, 0110011 and 01100110. Run `make test-all` to check release
and DWARF Armv8-A PIEs, 256 byte inputs against parity equations, all
120 codeword pairs, stdout and /dev/full (exit 1).
Native `make callgrind` was not run.
