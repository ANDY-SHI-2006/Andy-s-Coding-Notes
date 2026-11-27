# 5 Memory and Addressing

> Course source: borrows from lec3 (load-store architecture) and the data-definition style of labs 3/5 (https://huanwang.tech/csapc-26fall/lec03.html).
> Goals: master data definitions in .data, what la really does, the load/store family and offset addressing, and write an array-traversal program on your own.

## 5.1 The Load-Store Architecture

RISC-V is a strict **load-store architecture**: only load/store instructions such as `lw`/`sw` may access memory, while all arithmetic-logic instructions operate on registers only.
This contrasts sharply with x86's `add [mem], reg` (where an operand can be memory directly), and is one of the core meanings of "reduced": a single, simple memory path that is easy to pipeline.

Hence one iron rule: **when writing assembly, decide first where data lives (memory or register) and when to move it in and out**.
Registers are the workbench; memory is the warehouse.

## 5.2 Sections and Data Definitions

An assembly program has at least two sections:

| Section | Name | Contents |
|---------|------|----------|
| `.data` | data segment | global variables, arrays, strings and other initialized data |
| `.text` | code segment | instructions |

Data-definition directives in the `.data` section:

| Directive | Meaning | Example |
|-----------|---------|---------|
| `.word` | 32-bit word (4 bytes) | `arr: .word 1, 2, 3` |
| `.half` | 16-bit halfword (2 bytes) | `h: .half 42` |
| `.byte` | 8-bit byte | `b: .byte 0xFF` |
| `.string` | NUL-terminated string | `msg: .string "hi"` |
| `.align n` | align to 2^n bytes | `.align 2` aligns to 4 bytes |
| `.space n` | reserve n uninitialized bytes | `buf: .space 64` |

**A label is an address**.
Writing `arr: .word 1, 2, 3` makes the symbol `arr` stand for the starting address of that block. Labels occupy no storage; they merely name addresses.

![[memory-data-sections.png]]

> **Key point:** each number listed in a `.word` occupies 4 bytes, so consecutive array elements differ in address by 4; for byte arrays the stride is 1. Getting the stride wrong is the most common beginner bug.

## 5.3 Taking Addresses: What la Really Is

Chapter 3 revealed that `la` is a pseudoinstruction expanding into two real instructions. Understanding this is the key to "how a symbol becomes an address":

- **PC-relative addressing** (default in Ripes/GNU as): `la rd, sym` → `auipc rd, hi` + `addi rd, rd, lo`.
  `auipc` adds a 20-bit upper immediate (shifted left by 12) to the PC, and `addi` supplies the 12-bit lower offset. Neither instruction needs to know the absolute address — the code is position-independent.
- **Absolute addressing**: `lui rd, hi` + `addi rd, rd, lo`, constructing a 32-bit absolute address from a high 20 bits and a low 12 bits.

The actual hi/lo computation is done by the assembler and linker — symbol resolution (sym → numeric address) is one of the linker's core jobs (see Chapter 9).
Type `la a0, arr` in Ripes and check the disassembly pane on the right to see its true form.

## 5.4 The Load/Store Family

| Instruction | Meaning | Notes |
|-------------|---------|-------|
| `lw rd, imm(rs1)` | load word | rd = Mem[rs1+imm], 4 bytes |
| `sw rs2, imm(rs1)` | store word | Mem[rs1+imm] = rs2 |
| `lh` / `lhu` | load halfword | sign-extended / zero-extended |
| `sh` | store halfword | 2 bytes |
| `lb` / `lbu` | load byte | sign-extended / zero-extended |
| `sb` | store byte | 1 byte |

The difference between `lb` and `lbu` is a classic beginner trap: reading the byte `0xFF`, `lb` yields `0xFFFFFFFF` (-1) while `lbu` yields `0x000000FF` (255).
See the output of ch5-byte-load.s.

## 5.5 Offset Addressing and Array Traversal

The operand form `imm(rs1)` of load/store is **base-plus-offset addressing**: the effective address is rs1 + imm.
It is the natural tool for traversing arrays — use the base register as a pointer, stepping by one element per iteration:

```asm
    la   s1, arr        # s1 = &arr[0]
    lw   t6, 0(s1)      # t6 = arr[i]
    addi s1, s1, 4      # advance to the next element (4-byte stride)
```

`imm` is a 12-bit signed number (-2048 to 2047); for large arrays a "base + large-offset register" combination or repeated stepping is used.
**Alignment**: `lw` requires the address to be a multiple of 4 (in Ripes, unaligned accesses may trap or be split into two accesses), so make sure `.word` arrays are 4-byte aligned and `.half` arrays 2-byte aligned.

See ch5-array-sum.s for the complete example: define an array, loop to sum it, print the result.

## 5.6 Endianness

RISC-V is **little-endian**: a `.word 0x12345678` is laid out in memory from low to high address as `78 56 34 12`.
Don't be surprised when the byte order in the memory pane looks reversed relative to what you wrote — same as x86, opposite to network byte order (big-endian).

## 5.7 Summary

- Load-store architecture: memory is reached only via load/store; arithmetic touches registers only.
- Define data in `.data` with `.word/.half/.byte/.string`; a label is an address.
- `la` expands to `auipc`+`addi` (or `lui`+`addi`); symbol resolution belongs to the assembler/linker.
- The family `lw/sw/lh/lhu/lb/lbu/sb/sh`; mind sign vs zero extension.
- Base-plus-offset addressing is the basic array-traversal pattern; mind alignment and endianness.

## 5.8 Exercises

1. Modify ch5-array-sum.s: change the array to 16 elements `{1,2,...,16}` and predict the output before running.
2. Change the traversal stride from 4 to 8 (skipping every other element). With 16 elements, what gets printed?
3. What does `.byte 0x80` give under `lb` and `lbu` respectively? Why?
4. Use `.space` to reserve a 32-byte buffer, then write a loop that zeroes it (a store-instruction exercise).

> Next chapter: with memory and registers in hand we can write real control flow — the translation patterns for branches, jumps and loops.
