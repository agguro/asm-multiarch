// ==============================================================================
// Project:     asm-linux-maintenance (original: Standalone ESP32-C3 Vectorized Checksum Utility)
// File:         bin2hexascii_uint8.s
// Author:      agguro
// Date:        August 14, 2026
// Description: Branchless binary to hex-ASCII conversion.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
//
// Copyright 2026 agguro
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
// ==============================================================================

    .section .text
    .p2align 2
// Read the low byte of x0, returning the high digit in bits 8–15
// and low digit in bits 0–7. Clobbers x1–x3 and NZCV.
    .global bin2hexascii_uint8
    .type   bin2hexascii_uint8, %function
bin2hexascii_uint8:
    ubfx    w1, w0, #4, #4
    and     w0, w0, #15
    mov     w2, #7
    .irp    digit, w1, w0
    cmp     \digit, #10
    cset    w3, hs
    add     \digit, \digit, #'0'
    madd    \digit, w3, w2, \digit  // Skip punctuation before A
    .endr
    orr     w0, w0, w1, lsl #8
    ret
    .size   bin2hexascii_uint8, .-bin2hexascii_uint8

    .section .note.GNU-stack,"",%progbits
