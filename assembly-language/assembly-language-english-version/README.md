# Assembly Language (English Version)

Self-study notes on RISC-V assembly language (RV32I core, with the M extension where noted). The through-line is **learning to read and write assembly**: from ISA concepts, instruction encoding, registers and memory, branches and loops, and the calling convention, all the way to system calls and performance-oriented assembly analysis. The content borrows heavily from the lecture slides and Ripes labs of *Computer System Architecture and Parallel Computing* (Westlake University, Fall 2026, Huan Wang — [course page](https://huanwang.tech/csapc-26fall/index.html)). Example code follows the course kernel style and can be pasted directly into [Ripes](https://ripes.dk/) to run.

These notes complement the theory notes in `computer-architecture/`: those cover the "why" (microarchitecture, pipelining, cache principles), while these cover the "how" (instructions, encoding, assembly programs). Related chapters cross-link to each other.

## Contents

> Work in progress.

1. [Introduction to Assembly Language and RISC-V](01-introduction-to-assembly-and-riscv.md) — *ISA as the hardware/software interface, RISC vs CISC, the RISC-V family and extensions, setting up Ripes*
2. [From C to Assembly: Compilation Basics](02-from-c-to-assembly-compilation-basics.md) — *The compilation pipeline, gcc -S, reading the assembly skeleton of a C function*
3. [Instruction Formats and Machine Encoding](03-instruction-formats-and-machine-encoding.md) — *The R/I/S/B/U/J formats, MIPS comparison, hand-encoding, what pseudoinstructions really are*
4. [Registers and Arithmetic-Logic Instructions](04-registers-and-arithmetic-logic-instructions.md) — *x0–x31 and ABI names, arithmetic/logic/shift/compare instructions, immediates and pseudoinstructions*
5. [Memory and Addressing](05-memory-and-addressing.md) — *Data sections and directives, how la expands, load/store, offset addressing and alignment*
6. [Branches, Jumps and Loops](06-branches-jumps-and-loops.md) — *Conditional branches, translating if/while/for, loop unrolling*
7. [Functions and the Calling Convention](07-functions-and-calling-convention.md) — *jal/jalr, ra, arguments and return values, stack frames, recursion*
8. [System Calls and I/O](08-system-calls-and-io.md) — *The ecall mechanism, the Ripes/RARS convention, differences from the Linux ABI*
9. [Pseudoinstructions and the Assembler](09-pseudoinstructions-and-the-assembler.md) — *Common pseudoinstruction table, Ripes vs GNU as, symbols and linking basics*
10. [Assembly from a Performance Perspective](10-assembly-from-a-performance-perspective.md) — *The iron law T = IC × CPI × T_clk, walkthrough of the course lab kernels, stride and cache*

## Images

`../image/` is an image directory shared by both language versions, referenced with Obsidian wikilinks (e.g. `![[riscv-r-type-format.png]]`).

## Example Code

`../examples/en/` holds runnable RISC-V assembly examples (`.s` files) with English comments; the Chinese version lives in `../examples/zh/` (identical code, Chinese comments). All examples use the course-lab print/exit sequence (`li a7, 1` to print an integer, `li a7, 10` to exit) and run as-is in Ripes. Code blocks in the chapters match the scripts in `examples/`.

## Course Sources

- Course home page: https://huanwang.tech/csapc-26fall/index.html
- Main sources: lec2 (compilation basics), lec3 (instruction formats), lec6 (ISA design); labs 3–4 (pipelining and performance, kernels A-1 to A-6), lab5 (cache parameter sweeps)
