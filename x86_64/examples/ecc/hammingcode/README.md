# Hamming codes for a nibble

Run `make` and `build/release/hammingcode` to see Agguro's 2012
example. The four data bits 1011 become 0110011 and 01100110.
The archive cites [Hamming codes](http://users.cis.fiu.edu/~downeyt/cop3402/hamming.html).
Both NASM siblings, the GNU-as review and staging share the group
shift algorithm.

[The encoder](../../../lib/ecc/hamming.s) takes the low nibble of DIL
at hamming84. EAX returns the extended byte with the seven-bit word in
bits 7..1 and overall even parity in bit 0. RCX, RDX, R8, R9 and flags
are scratch. Positions count from one at the left. The first loop
reserves positions 1, 2 and 4 for parity and fills 3, 5, 6 and 7 with
data. For each check position p, collect p bits and skip p bits starting
at p. TEST reports even parity of each collected group via PF. RCL
appends each check bit through carry. The extension adds a final parity
bit over the whole word.

The program only encodes. The minimum distances of three and four
underlie single-error correction and, for the extended code, simultaneous
double-error detection. The maintained loop initializes AH and uses
registers for group counts so there is no leftover stack entry.

Linux AMD64 PIE with GNU binutils and listings. `make test-all` checks
both release and DWARF builds. Python checks the parity equations for
every input byte, both minimum distances across all 120 pairs, exact
stdout and /dev/full (exit 1). `make callgrind` profiles the example.
`make clean` removes local builds.
