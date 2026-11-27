# 4 Registers and Arithmetic/Logic Instructions

> Course source: draws on two's complement and integer representation from [Lecture 2: Numerical Representation](https://huanwang.tech/csapc-26fall/lec02.html), and RISC-V arithmetic and logic instructions from [Lecture 3: Instruction Set](https://huanwang.tech/csapc-26fall/lec03.html).
> Chapter goal: master x0–x31 and their ABI names, understand register preservation conventions, and use arithmetic, logic, shift, and comparison instructions to construct common operations.

## 4.1 The x0–x31 Register Model

RV32I has 32 general-purpose integer registers numbered `x0`–`x31`, each 32 bits wide. RV64I retains the same 32 numbers but makes each register 64 bits wide. Instructions select operands with 5-bit register numbers, while the register file holds values that the current program can directly use in computation.

![[riscv-register-file.png]]

### 4.1.1 General-Purpose but Assigned Roles

All registers except `x0` can be read and written by ordinary instructions. The ISA itself does not require a particular register to hold an argument or temporary result. Software components need shared conventions to combine functions and libraries, however, so the ABI assigns names and purposes to these registers.

The Ripes register view shows both `x` numbers and ABI names. These are two representations of the same registers: `a0` is `x10`, not a member of an additional register bank.

### 4.1.2 Useful Consequences of x0 Always Being Zero

Every bit of `x0` is fixed at zero. A result written to `x0` is discarded, and a read from `x0` always yields zero. This apparently special register unifies many operations without requiring new hardware instructions for each simple behavior.

- `nop` expands to `addi x0, x0, 0`: the computed result remains zero, and writing it to `x0` has no visible effect.
- `j label` expands to `jal x0, label`: it jumps normally but discards the unwanted return address into `x0`.
- `neg rd, rs` expands to `sub rd, x0, rs`: it uses `0 - rs` to obtain the negated value.
- The standard expansion of `mv rd, rs` is `addi rd, rs, 0`, which does not rely on `x0`; if only register-format instructions were allowed, `add rd, rs, x0` could express the same copy.

Thus, `x0` serves both as a source of constant zero and as a discard destination when no result register is needed. It is not an ordinary read-only temporary register, but a fixed zero value defined by the ISA.

## 4.2 ABI Names and Preservation Conventions

| Number | ABI name | Primary purpose | Call preservation role |
|--------|----------|-----------------|------------------------|
| x0 | zero | Always zero | Not applicable |
| x1 | ra | Return address | Caller-saved |
| x2 | sp | Stack pointer | Convention must be preserved across a call boundary |
| x3 | gp | Global pointer | Normally not freely allocatable |
| x4 | tp | Thread pointer | Normally not freely allocatable |
| x5–x7 | t0–t2 | Temporary values | Caller-saved |
| x8 | s0/fp | Saved register; may also serve as frame pointer | Callee-saved |
| x9 | s1 | Saved register | Callee-saved |
| x10–x17 | a0–a7 | First 8 integer arguments; a0–a1 also hold return values | Caller-saved |
| x18–x27 | s2–s11 | Saved registers | Callee-saved |
| x28–x31 | t3–t6 | Temporary values | Caller-saved |

Caller-saved means a function call may destroy the old value, so the caller must save it if needed after the call. Callee-saved means that if the called function uses those registers, it must restore their original values before returning. Using `a0`–`a7` for arguments does not automatically protect their contents, and `t0`–`t6` describe temporary roles rather than a hardware type.

This chapter establishes the names and responsibilities; Chapter 7 will explain saving and restoration in detail with stack frames. When reading assembly, watch for saved old values around `s` registers and for argument, return-value, or system-call conventions around `a` registers.

## 4.3 Arithmetic Instructions: add, sub, and addi

| Instruction form | Semantics | Description |
|------------------|-----------|-------------|
| `add rd, rs1, rs2` | `rd = rs1 + rs2` | Add two registers |
| `sub rd, rs1, rs2` | `rd = rs1 - rs2` | Subtract two registers |
| `addi rd, rs1, imm` | `rd = rs1 + sext(imm)` | Add a sign-extended 12-bit signed immediate to a register |

RV32I integer addition and subtraction operate on 32-bit binary patterns and write the result to the destination register. Signed values use two's complement, so the same bitwise addition serves both signed and unsigned low-order results. The difference lies in how later operations interpret or compare those bits.

Base RISC-V integer addition and subtraction do not automatically raise arithmetic exceptions on overflow; they retain the low 32 bits, equivalent to reduction modulo `2^32`. For example, adding 1 to the largest positive signed integer produces `0x80000000`, interpreted as `-2147483648` in signed two's complement. Software that needs overflow detection must check explicitly rather than waiting for an automatic processor error.

The complete example below corresponds to [`ch4-arithmetic-logic.s`](../examples/en/ch4-arithmetic-logic.s). It demonstrates addition, subtraction, three bitwise logic operations, and immediate addition, printing each result:

```asm
.text
.globl main
main:
    li   t0, 20       # First operand
    li   t1, 6        # Second operand
    add  a0, t0, t1   # Addition: 20 + 6 = 26
    li   a7, 1
    ecall
    sub  a0, t0, t1   # Subtraction: 20 - 6 = 14
    li   a7, 1
    ecall
    and  a0, t0, t1   # Bitwise AND: 20 & 6 = 4
    li   a7, 1
    ecall
    or   a0, t0, t1   # Bitwise OR: 20 | 6 = 22
    li   a7, 1
    ecall
    xor  a0, t0, t1   # Bitwise XOR: 20 ^ 6 = 18
    li   a7, 1
    ecall
    addi a0, t0, -5   # Immediate addition: 20 + (-5) = 15
    li   a7, 1
    ecall
    li   a7, 10       # Exit program
    ecall
```

Before every print, the program sets `a7=1` again so that the system-call number does not depend on state left by a previous service. Source operands `t0` and `t1` remain unchanged, while each result is written in turn to print argument register `a0`.

**Expected output**:

```text
26
14
4
22
18
15
```

## 4.4 Logic, Shift, and Comparison Instructions

Logic instructions process register values bit by bit, shift instructions move entire bit patterns, and comparison instructions write a comparison result as 0 or 1. None requires a memory operand, consistent with the RISC-V load-store style.

### 4.4.1 and, or, xor, and Their Immediate Forms

| Instruction | Semantics | Common use |
|-------------|-----------|------------|
| `and rd, rs1, rs2` | Bitwise AND | Retain bits selected by a mask |
| `or rd, rs1, rs2` | Bitwise OR | Set selected bits |
| `xor rd, rs1, rs2` | Bitwise XOR | Toggle selected bits or detect bit differences |
| `andi rd, rs1, imm` | Bitwise AND with a sign-extended immediate | Use an in-instruction constant as a mask |
| `ori rd, rs1, imm` | Bitwise OR with a sign-extended immediate | Set a constant bit pattern |
| `xori rd, rs1, imm` | Bitwise XOR with a sign-extended immediate | Toggle bits with a constant; `xori rd, rs, -1` performs bitwise NOT |

These instructions compute each bit independently, without arithmetic carries between adjacent bits. For example, the low 5 bits of 20 are `10100` and those of 6 are `00110`, so AND gives `00100` (4), OR gives `10110` (22), and XOR gives `10010` (18).

### 4.4.2 sll, srl, sra, and slt

| Category | Instruction | Semantics or characteristic |
|----------|-------------|------------------------------|
| Shift left | `sll rd, rs1, rs2` | Shift amount in a register; fill low bits with zero |
| Logical right shift | `srl rd, rs1, rs2` | Shift amount in a register; fill high bits with zero |
| Arithmetic right shift | `sra rd, rs1, rs2` | Shift amount in a register; replicate the original sign bit |
| Immediate left shift | `slli rd, rs1, shamt` | Specify the left-shift amount with an immediate |
| Immediate logical right shift | `srli rd, rs1, shamt` | Specify the logical right-shift amount with an immediate |
| Immediate arithmetic right shift | `srai rd, rs1, shamt` | Specify the arithmetic right-shift amount with an immediate |
| Signed comparison | `slt rd, rs1, rs2` | Write 1 if `rs1 < rs2`, otherwise write 0 |
| Signed immediate comparison | `slti rd, rs1, imm` | Signed comparison with a sign-extended immediate |
| Unsigned comparison | `sltu rd, rs1, rs2` | Interpret both operands as unsigned and compare |

A left shift by `k` bits multiplies the low-order result by `2^k`, so constant multiplication can be decomposed into shifts and additions or subtractions. Right shifts require choosing between logical and arithmetic forms: arithmetic right shift fills with 1 for negative two's-complement values to preserve the sign, while logical right shift treats the same pattern as unsigned.

The complete example below corresponds to [`ch4-shift-multiply.s`](../examples/en/ch4-shift-multiply.s). It uses no multiply instruction, instead computing `9 × 7` through `7x = 8x - x`:

```asm
.text
.globl main
main:
    li   t0, 9        # Original value x = 9
    slli t1, t0, 3    # Shift left by 3 bits to obtain 8x = 72
    sub  a0, t1, t0   # 8x - x = 7x = 63
    li   a7, 1        # System call 1: print integer
    ecall
    li   a7, 10       # System call 10: exit program
    ecall
```

**Expected output**:

```text
63
```

## 4.5 Immediate Bounds and Large-Constant Construction

The immediate field of I-type arithmetic and logic instructions is only 12 bits and is interpreted as signed, so its directly encodable range is `-2048`–`2047`. A form such as `addi a0, a0, 3000` exceeds the immediate capacity of one I-type instruction. An assembler may reject it or use tool-supported alternative handling; do not assume it remains one `addi`.

`lui rd, imm20` uses a 20-bit immediate field and writes `imm20 << 12` into `rd`, with the low 12 bits cleared. It does not simply place a 20-bit number in the low 20 bits; it constructs the upper part of a 32-bit value, after which `addi` can supply the low 12 bits.

`li` delegates the intent of loading a constant to the assembler. A small constant may generate only one `addi`. To construct a large constant such as `0x12345678`, a common expansion uses `lui` to form `0x12345000`, followed by `addi` to add `0x678`. If the low 12 bits would be interpreted as negative, the assembler must adjust the upper part accordingly. The exact expansion depends on the constant and assembler and should be confirmed in disassembly.

This explains why whether an immediate fits in an instruction is different from whether a register can hold the value. A register can hold a 32-bit pattern, but one I-type instruction carries only a 12-bit signed immediate; large constants require cooperation among multiple instructions.

## 4.6 Quick Reference for Common Pseudo-Instructions

| Pseudo-instruction | Equivalent expansion | Effect |
|--------------------|----------------------|--------|
| `mv rd, rs` | `addi rd, rs, 0` | Copy a register value |
| `not rd, rs` | `xori rd, rs, -1` | Bitwise NOT |
| `neg rd, rs` | `sub rd, x0, rs` | Two's-complement negation |
| `nop` | `addi x0, x0, 0` | No visible state change |
| `j label` | `jal x0, label` | Unconditional jump without saving a return address |
| `jr rs` | `jalr x0, 0(rs)` | Jump to the address in a register |
| `ret` | `jalr x0, 0(ra)` | Return to the address saved in `ra` |
| `beqz rs, label` | `beq rs, x0, label` | Branch if a register is zero |
| `bnez rs, label` | `bne rs, x0, label` | Branch if a register is nonzero |

These names reduce source noise without adding new processor operations. `j` and conditional-branch pseudo-instructions will be used again for control flow in Chapter 9, and `ret` has already appeared in function-call examples. Learn both the readable form and the real expansion so that pseudo-instructions are not mistaken for independent machine-code formats.

## 4.7 Summary

This chapter established the basic vocabulary for register operations:

- RV32I provides `x0`–`x31`, with `x0` fixed at zero. Writes to `x0` are discarded, supporting operations such as `nop` and unconditional jumps.
- The ABI names registers in `a`, `t`, `s`, and other series and assigns roles for arguments, return values, return addresses, and the stack pointer.
- Temporary and argument registers are generally caller-saved, while `s` registers are callee-saved; Chapter 7 will expand this with stack frames.
- `add`, `sub`, and `addi` perform integer addition and subtraction, and base instructions do not automatically raise exceptions on overflow.
- `and/or/xor`, shifts, and the `slt` family support bit manipulation, displacement, and 0/1 comparison results respectively.
- An I-type immediate is a 12-bit signed value in `-2048`–`2047`; `lui` supplies a 20-bit upper field, and `li` selects a suitable construction sequence for large constants.
- Common pseudo-instructions are shorthand for real instructions. Inspect disassembly when debugging or counting instructions.

## 4.8 Exercises

1. Without `mul`, use shifts and addition or subtraction to compute and print seven times a register value. Start with input 9 and compare against `ch4-shift-multiply.s`, then test 0, 1, and 10.
2. Combine `slt` with a conditional branch to implement `max(a, b)`: select `b` if `a < b`, otherwise select `a`. Verify signed comparison with equal inputs and mixed positive and negative inputs.
3. Predict and run the effect of `xori a0, a0, -1`. How is it related to `not a0, a0`, and why can immediate `-1` represent an all-ones mask?
4. Apply `srl` and `sra` to one positive and one negative value. Record the results and explain the difference in high-bit filling.
5. Decide which of `addi t0, t1, 2047`, `addi t0, t1, 2048`, and `addi t0, t1, -2048` can be encoded directly by one I-type instruction, and explain the boundaries.
6. Explain why a function can freely use `t0` without restoring its old value but cannot treat `s0` the same way. What should a called function do if it really needs `s0`?

> Next chapter: [Chapter 5](05-memory-and-addressing.md) will distinguish text and data sections and use loads and stores to transfer bytes, halfwords, and words between registers and memory.
