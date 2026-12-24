# GNU assembler coding style

This is the permanent coding standard for maintained GNU-as sources in
`x86_64/`, `aarch64/` and `riscv64/`. It reflects agguro's preferred
style in asm-entropy-daemon (chaos_engine.s). Read it together with AGENTS.md.
It does not authorize formatting the NASM archive, review tree or other subtrees.

## 1. File headers

Every maintained assembly source (`.s`), include (`.inc`) and linker script
(`.ld`) must begin with a meaningful header, using the appropriate comment
syntax for the file and architecture. Use a consistent equals-sign
divider in the style below. Align the metadata fields; omit trailing whitespace.

```asm
# =============================================================================
# Project:      asm-linux-maintenance
# File:         <filename>
# Author:       <original author(s), if known>
# Date:         <original date, if known>
# Description:
#   <Explain what this source does and why it exists.>
#
#   <Describe the actual algorithm, significant design choices, variants,
#    state machine, calling conventions or I/O when relevant.>
#
# Memory Layout:
#   <Include only if the program owns a nontrivial memory layout. Document
#    buffer sizes, alignment, offsets, units and reserved fields.>
#
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
#
# <Original copyright notices and applicable license notice/text>
# =============================================================================
```

This template describes structure, not literal file contents. Never leave
placeholders in finished code. The optional sections must reflect real
properties of the implementation; straightforward examples need only a short
description. For a complex example, a header comparable to the supplied
chaos_engine.s header is welcome: document the actual algorithm, memory
layout, record sizes, offsets, flags, ownership and protocol invariants.

Preserve original copyright, license, author, attribution and date information.
Do not invent an author/date, imply that Codex authored the historical code,
change a license to Apache-2.0 just because the style reference uses that license,
or discard original legal notices during a merge. If unknown, state that
clearly or omit the unavailable field and document provenance in the README.
When applicable, record porting/modification separately from original authorship.
Use the applicable source/repository license, keeping its required full notices.
Use the correct architecture and ABI in each header (including non-Linux
boot/firmware and non-PIE examples). No x86-specific template copied into ARM
or RISC-V files without adapting it.

## 2. Layout and notation

- GNU as, lowercase instructions, registers and directives when conventional.
- x86_64: AT&T operand order, percent-prefixed registers, dollar-prefixed
  immediates, explicit operand size when ambiguous and RIP-relative data access
  for PIE/PIC. Do not retain `.intel_syntax` in maintained x86_64 sources.
- AArch64: native GNU-as syntax, appropriate register widths and ABI.
  RISC-V: GNU-as syntax, appropriate integer/floating/vector register names
  and explicit ISA/ABI configuration.
- Use `.s` for assembler, `.inc` for assembler include files, `.ld` for
  linker scripts. Preserve necessary data/fixture file extensions.
- Four ASCII spaces for indentation in assembly; no tabs or trailing spaces.
  Makefile recipe tabs remain mandatory. Align mnemonics and operand columns
  using spaces. Prefer a single space after operand commas (including AT&T
  address expressions). Use readable columns; do not distort long operands.
- Labels at column 1, instructions/directives in an indented mnemonic column,
  with consistent operand alignment and readable blank lines between sections,
  functions and logical blocks. Avoid arbitrary extra indentation.
- Use descriptive symbols, consistent lower_snake_case for new functions and
  data, descriptive unique `.L...` local labels, and uppercase names for new
  constants. Preserve public symbol names and documented ABI compatibility;
  change them only deliberately with all callers migrated or compatibility
  aliases. Avoid generic labels such as loop1/next2 when a semantic name fits.
- Declare sections and visibility explicitly. Use applicable `.type`,
  `.size`, `.global` and alignment/CFI directives for ELF functions and data;
  adapt the GNU-as type notation and comments to each target. Add
  `.note.GNU-stack` where supported and appropriate. Never request an
  executable stack unless explicitly necessary and documented.
- Separate read-only data, initialized writable data, zero-initialized data
  and executable code. Use meaningful named constants, especially for syscall
  numbers, flags, sizes, offsets and error codes; avoid unexplained magic
  numbers. Preserve exact bit widths and alignment requirements.
- Keep reusable definitions and macros in include/, reusable routines in lib/,
  local and example-specific definitions next to their example. Use assembler
  `.include` and explicit include search paths; avoid reliance on a particular
  home directory or absolute paths.

## 3. Comments are mandatory

All maintained code comments and documentation are in English. Be generous
with useful comments, without turning a short routine into a book. Explain
**why**, not just the spelling of an instruction.

Every nontrivial routine has a function header immediately before its
declaration/definition, including purpose, inputs and outputs (registers,
memory, sizes, units), calling convention, clobbers and flags, error/return
semantics, side effects, ownership/aliasing and alignment requirements where
relevant. Document nonstandard private conventions explicitly.

Add concise inline or block comments throughout the implementation:
register allocation and lifetimes, intent of bitwise masks/shifts, algorithmic
steps, loop invariants, stack frame and call alignment, syscall semantics,
branch conditions, error paths, SIMD lane layout and tail handling, concurrency
and memory ordering, special cases and performance trade-offs. Explain
counterintuitive instructions. Avoid redundant comments on obvious instructions
unless this is a teaching example and the extra explanation helps a learner.
Never delete useful original comments simply to satisfy a formatter.

Example (illustrative x86_64 GNU-as style):

```asm
    .section .text

# -----------------------------------------------------------------------------
# Function:     string_length
# Description:
#   Calculate the length of a null-terminated byte string.
#
# Input:
#   rdi         Address of a readable null-terminated string
#
# Output:
#   rax         Length in bytes, excluding the null terminator
#
# Clobbers:
#   rax, rflags
# -----------------------------------------------------------------------------

    .global string_length
    .type   string_length, @function

string_length:
    xor     %eax, %eax              # Start with a zero byte count

.Lstring_length_scan:
    cmpb    $0, (%rdi, %rax)         # Stop at the first null byte
    je      .Lstring_length_done

    inc     %rax                    # Advance to the next byte
    jmp     .Lstring_length_scan

.Lstring_length_done:
    ret

    .size   string_length, .-string_length

    .section .note.GNU-stack,"",@progbits
```

The example illustrates formatting and documentation, not a requirement to
replace existing optimized string-length implementations with a byte loop.

## 4. Correctness is part of style

- Follow System V AMD64, AAPCS64 and RISC-V psABI (document the chosen ABI;
  RV64GC/LP64D is a suggested general-purpose target when available). Distinguish
  function calling conventions from Linux syscall conventions.
- Honor callee-saved registers, stack alignment at each call site, stack
  restoration, floating-point/vector rules, direction flag and syscall clobbers.
  Preserve required state on all return paths. Check the actual ABI for
  external libraries, callback entry points, variadic calls, process entry and
  multi-threaded code. No assumption that these all have the same prologue.
- Use PIC/PIE for ordinary Linux examples, with safe relocations and no text
  relocations. Document exceptions instead of forcing boot/raw/legacy code into
  an inappropriate executable model.
- Choose baseline CPU instructions unless a documented variant requires a
  specific extension. Gate such variants with feature checks or explicit
  prerequisites; don't silently replace specialized algorithms by scalar
  implementations or execute unsupported instructions.
- Keep arithmetic width, signedness, bounds, overflow behavior, buffer size,
  pointer validity and error handling clear. Do not introduce semantic changes
  under the pretext of reformatting.
- Preserve meaningful variants and independent algorithmic experiments.

## 5. Per-example documentation and maintenance

Every example directory must contain README.md and a Makefile. Every library
routine or logical group also has concise API and build documentation. A README
must explain purpose, origin (archive and improved-source paths), algorithm,
architecture/ISA requirements, variants and exact build selection, dependencies,
build/run commands, expected output or behavior, test procedure and observed
limitations. For graphical and hardware examples describe how to test safely.
Use relative links inside this repository.

Keep a scoped style checker under the maintained architecture tools/ or a
shared maintenance tools location, with documented invocation. Check mechanical
rules (headers, whitespace, indentation, forbidden syntax, file conventions)
without destructively rewriting code. Exclude archives, other subtrees and
third-party data; permit explicit justified exceptions for special syntax,
generated fixtures or legal text. The checker supplements, not replaces,
manual review of correctness and comment quality.
