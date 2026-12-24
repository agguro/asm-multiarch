# CUDA Kernels: Math & Vector Operations

## Build Status
- **Target Architecture:** sm_61 (Pascal)
- **Toolchain:** Meson + ptxas
- **Output:** .cubin

## Requirements
All kernels in this library are:
1. **ABI Proof:** Parameters are loaded strictly from the `.param` space.
2. **Stack Alignment Proof:** Independent of host stack state.
3. **64-bit Ready:** Full `.address_size 64` support.

## Kernel Manifest

### `gpu_vector_add`
High-performance element-wise addition of two floating-point vectors ($C = A + B$).
- **Algorithm:** Grid-Stride Loop.
- **Inputs:** 
  - `a`: Pointer to Vector A (f32)
  - `b`: Pointer to Vector B (f32)
  - `c`: Pointer to Output Vector C (f32)
  - `n`: Total element count (u64)
- **Key Features:** 
  - **Grid-Stride:** Automatically handles arrays larger than the maximum GPU grid size by looping within threads.
  - **Coalesced Access:** Optimized for aligned memory throughput.
  - **Bounds Safety:** Includes 64-bit bounds checking to prevent OOB (Out-of-Bounds) access.

## Optimization Notes
The `gpu_vector_add` kernel is designed to be "set and forget." Whether you launch 1024 threads or 1 million, the grid-stride logic ensures all `n` elements are processed efficiently without needing to recompile or change the kernel logic for different array sizes.

## Compilation
To compile:
```bash
meson compile -C builddir kernels

---
*Note: Part of a library of snippets focused on ABI-proof and stack alignment proof functions.*