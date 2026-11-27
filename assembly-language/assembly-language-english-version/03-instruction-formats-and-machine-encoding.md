# 3 Instruction Formats and Machine Encoding

> Course source: draws on the instruction encoding formats in [Lecture 3, slides P4–P9](https://huanwang.tech/csapc-26fall/lec03.html), and the practice of inspecting machine code and disassembly in Ripes from [Lab 3, Task 3.0](https://huanwang.tech/csapc-26fall/lab3-4-ripes.html).
> Chapter goal: recognize the six basic RISC-V instruction formats, encode an instruction by hand, and distinguish pseudo-instructions in assembly source from real machine instructions.

## 3.1 Fixed-Length Instructions and Common Fields

An assembler ultimately converts mnemonics, registers, and immediates into bit strings that a processor can decode. Basic RV32I instructions are fixed at 32 bits, with a defined position and width for every field. Machine code is not a number to memorize as a whole; it is the result of concatenating fields according to a format.

### 3.1.1 Why Use 32-Bit Fixed-Length Instructions

Fixed-length encoding makes instruction fetch and decoding regular. Without the compressed extension, the next sequential basic instruction is at `pc + 4`, and hardware can read the opcode and register numbers at fixed positions. Regular formats reduce decoding cases and support simple datapaths and pipelines.

Fixed length does not mean that every instruction uses exactly the same layout. RISC-V keeps fields such as `opcode`, `rd`, and `rs1` in consistent positions where possible, while arranging the remaining bits around immediate requirements. The RISC-V C extension can also provide 16-bit compressed instructions, so it is inaccurate to claim that every RISC-V instruction is 32 bits. This chapter concerns base integer instructions without the C extension.

### 3.1.2 Seven Common Field Names

| Field | Meaning | Purpose |
|-------|---------|---------|
| opcode | Operation code | Distinguishes major instruction groups and helps identify the operation |
| rd | Destination register | Selects where a result or loaded value is written |
| funct3 | 3-bit function code | Refines the operation within an opcode group |
| rs1 | First source register | Supplies the first register operand or a base address |
| rs2 | Second source register | Supplies the second register operand or data to store |
| funct7 | 7-bit function code | Works with funct3 to distinguish operations in the same format |
| immediate | Immediate | Stores a constant, offset, or jump distance directly in the instruction |

Registers `x0`–`x31` require 5-bit numbers, so `rd`, `rs1`, and `rs2` are each 5 bits wide. Not every format contains every field: I-type has no `rs2` or `funct7`, while U-type leaves most bits to the immediate.

## 3.2 The Six Instruction Formats

RV32I commonly uses six basic formats: R, I, S, B, U, and J. The letters help recall register operations, immediates, stores, branches, upper immediates, and jumps, but the normative bit tables define the actual layouts.

![[riscv-six-formats.png]]

### 3.2.1 R-Type: Register-to-Register Operations

R-type is used when two source registers participate in an operation and a result is written to a destination register. Typical examples include `add`, `sub`, `and`, and `or`.

![[riscv-r-type-format.png]]

| Bits | 31:25 | 24:20 | 19:15 | 14:12 | 11:7 | 6:0 |
|------|-------|-------|-------|-------|------|-----|
| Field | funct7 | rs2 | rs1 | funct3 | rd | opcode |
| Width | 7 | 5 | 5 | 3 | 5 | 7 |

In `add t0, t1, t2`, the assembly operand order is `rd, rs1, rs2`, corresponding to `t0`, `t1`, and `t2`. The `funct7` and `funct3` fields supplement `opcode`, allowing hardware to distinguish `add` from other operations in the same format.

### 3.2.2 I-Type and S-Type: Immediates and Stores

| Format | Bit layout, from most significant to least significant | Typical instructions |
|--------|--------------------------------------------------------|----------------------|
| I-type | imm[11:0] (31:20); rs1 (19:15); funct3 (14:12); rd (11:7); opcode (6:0) | `addi`, `lw` |
| S-type | imm[11:5] (31:25); rs2 (24:20); rs1 (19:15); funct3 (14:12); imm[4:0] (11:7); opcode (6:0) | `sw` |

I-type places a 12-bit immediate contiguously in the upper 12 bits. `addi a0, a0, 1` uses it for the constant 1; `lw t0, 8(sp)` uses it for byte offset 8, with `rs1=sp` providing the base address. S-type has no `rd`, because a store does not write a register. Its `rs2` holds the data to write to memory, while its immediate is split into upper 7 and lower 5 bits.

### 3.2.3 B-Type, U-Type, and J-Type: Branches and Jumps

| Format | Bit layout, from most significant to least significant | Typical instructions |
|--------|--------------------------------------------------------|----------------------|
| B-type | imm[12] (31); imm[10:5] (30:25); rs2 (24:20); rs1 (19:15); funct3 (14:12); imm[4:1] (11:8); imm[11] (7); opcode (6:0) | `beq` |
| U-type | imm[31:20] (31:12); rd (11:7); opcode (6:0) | `lui`, `auipc` |
| J-type | imm[20] (31); imm[10:1] (30:21); imm[11] (20); imm[19:12] (19:12); rd (11:7); opcode (6:0) | `jal` |

B-type and J-type immediates encode byte offsets relative to the current instruction. Their lowest bit is omitted because instruction addresses are aligned to at least 2 bytes. U-type supplies the upper 20 bits: `lui` loads them into the upper part of a destination register and clears the low 12 bits, while `auipc` shifts them left by 12 and adds the current `pc`.

Immediates in S, B, and J formats contain scattered bits: one logical constant is split among noncontiguous machine-code fields. This keeps other fields aligned with formats such as R-type where possible and simplifies hardware decoding. The assembler handles the splitting and reassembly, so programmers rarely need to do it by hand.

## 3.3 Comparison with MIPS Fields

RISC-V and MIPS both use regular register-format instructions, but their field order, widths, and opcode assignments differ. The table compares semantic roles in R-type; it does not imply that machine code can be exchanged between the two ISAs.

| RISC-V R-type | MIPS R-type | Relationship |
|---------------|-------------|--------------|
| opcode | op | Both are opcodes; MIPS R-type fixes op to 0 and distinguishes operations mainly through funct |
| rs1 | rs | First source register |
| rs2 | rt | Second source register |
| rd | rd | Destination register |
| funct3 + funct7 | funct | Together refine the operation, but with different widths and encoding values |
| No equivalent | shamt | The 5-bit shift amount used by MIPS register-format shifts; RISC-V uses other instruction layouts |

In particular, the table maps function rather than left-to-right position. RISC-V places `rd` in a fixed low-order region, whereas MIPS R-type places `rd` and `shamt` after its source-register fields.

## 3.4 Hands-On Encoding: add t0, t1, t2

The goal of manual encoding is not to memorize a final hexadecimal number, but to practice recovering every bit field from the assembly operands. First map the ABI names to register numbers: `t0=x5`, `t1=x6`, and `t2=x7`. For `add`, an R-type instruction, `opcode=0110011`, `funct3=000`, and `funct7=0000000`.

### 3.4.1 Deriving Each Field

| Field | Source | Binary value |
|-------|--------|--------------|
| funct7 | Fixed function code for add | 0000000 |
| rs2 | t2 = x7 | 00111 |
| rs1 | t1 = x6 | 00110 |
| funct3 | Fixed function code for add | 000 |
| rd | t0 = x5 | 00101 |
| opcode | R-type integer operation | 0110011 |

Concatenating the R-type fields from high to low gives `0000000 00111 00110 000 00101 0110011`. Grouping the bits in fours gives `0000 0000 0111 0011 0000 0010 1011 0011`, so the machine code is `0x007302B3`.

The fields can also be treated as integers and combined with shifts: `0<<25 | 7<<20 | 6<<15 | 0<<12 | 5<<7 | 0x33`, which again produces `0x007302B3`. This approach is useful for checking with a calculator or script, but exams and debugging still require understanding where each term comes from.

### 3.4.2 Verifying in Ripes

The complete example below corresponds to [`ch3-machine-code-add.s`](../examples/en/ch3-machine-code-add.s). It computes `6 + 7` and prints 13, but the main observation is the 32-bit machine code associated with `add t0, t1, t2` in the disassembly pane:

```asm
.text
.globl main
main:
    li   t1, 6        # t1 = x6, the first source operand
    li   t2, 7        # t2 = x7, the second source operand
    add  t0, t1, t2   # t0 = x5; machine code should be 0x007302B3
    mv   a0, t0       # Move the result to the print argument register
    li   a7, 1        # System call 1: print integer
    ecall
    li   a7, 10       # System call 10: exit program
    ecall
```

After assembling, locate this `add` in the disassembly or memory view; its encoding should appear as `007302b3`. Hexadecimal letter case and the presence or absence of a `0x` prefix do not change the value. Then single-step past `add` and confirm that `t0` becomes 13, connecting field derivation, machine code, and instruction semantics.

**Expected output**:

```text
13
```

## 3.5 What Pseudo-Instructions Really Are

Pseudo-instructions make source code concise, but the processor executes only real ISA instructions. The assembler replaces each pseudo-instruction with one or more real instructions, so disassembly describes actual execution better than counting source lines.

### 3.5.1 li, la, and nop

| Pseudo-instruction | Common real-instruction expansion | Purpose |
|--------------------|-----------------------------------|---------|
| `li rd, constant` | A small constant may use one `addi`; larger constants commonly use `lui` with `addi` | Load a constant into a register |
| `la rd, symbol` | Usually `auipc` plus `addi` to form the symbol address | Load a label address into a register |
| `nop` | `addi x0, x0, 0` | Execute an operation with no visible general-register change |

The expansion of `li` is not a fixed template; it depends on the constant and assembler. A small constant may need only `addi rd, x0, imm`. To construct a 32-bit value, a common strategy uses `lui` for the upper 20 bits and `addi` for the low 12 bits. A value such as `0x12345` may instead require just one `lui`, so inspect the actual disassembly rather than assuming every `li` becomes exactly two instructions.

`la` obtains an address, not the data stored at that address. Although `nop` writes its result to `x0`, `x0` always remains zero, leaving no visible register change. Labels and assembler directives such as `.data` do not occupy machine-instruction slots either. Together, these observations show that **the number of lines you write is not the number of instructions in the program**.

The complete example below corresponds to [`ch3-pseudo-expansion.s`](../examples/en/ch3-pseudo-expansion.s). Inspect `li`, `la`, and `nop` in the disassembly pane, then single-step to check that `t0` holds the address of `value`:

```asm
.data
value:
    .word 42

.text
.globl main
main:
    li   a0, 0x12345  # Load a large constant; inspect its expansion in disassembly
    li   a7, 1        # System call 1: print integer
    ecall
    la   t0, value    # Obtain the address of value, not the 42 stored there
    nop               # Equivalent to addi x0, x0, 0
    li   a7, 10       # System call 10: exit program
    ecall
```

**Expected output**:

```text
74565
```

### 3.5.2 Does a 64-Bit CPU Change Instruction Length

Not merely because the CPU is 64-bit. RV64I still uses fixed-length 32-bit base instructions; it widens architectural state such as general registers and addresses to 64 bits and adds or adjusts instruction semantics accordingly. Instruction length is determined by the ISA and its extensions, not by data-bus width. With the C extension enabled, 16-bit instructions may also appear.

## 3.6 Summary

This chapter broke assembly statements into bit fields that a processor can decode:

- Base RV32I instructions are fixed at 32 bits. Six formats share some field positions while arranging immediates for operations, stores, and jumps.
- R-type contains `funct7/rs2/rs1/funct3/rd/opcode` in order; I, S, B, U, and J use their own immediate layouts.
- Scattered immediate bits in S, B, and J support regular decoding, and the assembler performs the splitting and reassembly.
- Concatenating the fields of `add t0, t1, t2` yields `0x007302B3`, which can be verified in the Ripes disassembly pane.
- `li`, `la`, and `nop` are pseudo-instructions; source lines, labels, and real machine instructions cannot be equated by count.
- Base RV64I instructions remain 32 bits. Instruction length comes from the ISA and extensions, not CPU data-bus width.

## 3.7 Exercises

1. Encode `addi a0, a0, 1` by hand. Given `a0=x10`, I-type `opcode=0010011`, and `funct3=000`, write the immediate, `rs1`, `funct3`, `rd`, and `opcode` in order, then form the hexadecimal machine code.
2. Enter `li a0, 0x12345` in Ripes and record its disassembly expansion. Then try `li a0, 1` and `li a0, 0x12345678`, comparing how many real instructions the three constants require.
3. Change the destination register in `ch3-machine-code-add.s` to `t3`. Look up its number and predict the new machine code before verifying it in Ripes. Which fields stay unchanged?
4. Explain why S-type has no `rd` but still needs both `rs1` and `rs2` register fields.
5. Judge and explain: if source code has 20 lines, it must assemble into exactly 20 machine instructions.
6. Judge and explain: an RV64I processor has a wider datapath, so all its base instructions must be encoded as 64 bits.

> Next chapter: [Chapter 4](04-registers-and-arithmetic-logic-instructions.md) organizes x0–x31 and their ABI names, then operates on those registers with arithmetic, logic, shift, and comparison instructions.
