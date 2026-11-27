# 9 Pseudoinstructions and the Assembler

> Course source: the "true form of pseudoinstructions" observation method from lab 3 task 3.0 (https://huanwang.tech/csapc-26fall/lab3-4-ripes.html), plus general GNU toolchain knowledge.
> Goals: build a complete pseudoinstruction-to-instruction mapping, learn the syntax differences between Ripes and GNU as, and understand the basic division of labor between symbol resolution and linking.

## 9.1 Why Pseudoinstructions Exist

RV32I has only a few dozen real instructions, yet programs constantly need operations like "load a large constant", "take an address" or "return from a function". The assembler wraps these frequent patterns as **pseudoinstructions** — they occupy no opcode, they are just shorthand that expands into one or more real instructions at assembly time.

Pseudoinstructions add no hardware cost; they only lower the cost of writing and reading code for humans. The way to judge the "real cost" of a piece of assembly is simple: **look at the disassembly**.

## 9.2 Common Pseudoinstruction Table

| Pseudoinstruction | Expansion | Meaning |
|-------------------|-----------|---------|
| `li rd, imm` | lui + addi (as needed) | load a 32-bit constant |
| `la rd, sym` | auipc + addi | take a symbol's address (PC-relative) |
| `mv rd, rs` | addi rd, rs, 0 | copy a register |
| `not rd, rs` | xori rd, rs, -1 | bitwise NOT |
| `neg rd, rs` | sub rd, x0, rs | negate |
| `nop` | addi x0, x0, 0 | no operation |
| `j L` | jal x0, L | unconditional jump |
| `jr rs` | jalr x0, 0(rs) | register-indirect jump |
| `ret` | jalr x0, 0(ra) | function return |
| `beqz/bnez rs, L` | beq/bne rs, x0, L | branch on zero/nonzero |
| `bgt/ble rs1,rs2,L` | blt/bge with swapped operands | reversed comparison |

See ch9-pseudoinstr.s for a runtime demo; a more systematic verification is to type the left column into the Ripes editor line by line and watch the expansions appear in the disassembly pane on the right.

## 9.3 Syntax Differences: Ripes vs GNU as

For teaching, Ripes is compatible with the RARS style; the real toolchain's GNU as (invoked by riscv64-unknown-elf-gcc) differs slightly — keep this in mind when porting examples:

| Topic | Ripes/RARS style | GNU as style |
|-------|------------------|--------------|
| strings | `.string "hi"` | `.string` (same meaning) or `.asciz` |
| global symbols | `.globl main` | `.globl main` (identical) |
| entry point | execution starts at `main` | needs a runtime / \_start; with libc the entry lives in the library |
| print/exit | ecall a7=1/10 | call libc or use Linux-ABI syscalls (Chapter 8) |
| disassembly | real-time in the editor | objdump -d |

Essentially **the mnemonics are identical**; the differences concentrate on pseudoinstruction boundaries, section-declaration details and runtime conventions.

## 9.4 Symbol Resolution and Linking Basics

Chapter 5 said a label is an address and la stitches an address from two instructions — but "which number a label corresponds to" is answered in two steps:

1. **Assembly**: the assembler translates `.s` into `.o` (machine code + relocation table). Addresses computable within this file are filled in directly; cross-file references and the hi/lo split of la/lui are recorded as "to be relocated" entries.
2. **Linking**: the linker merges multiple `.o` files, assigns final addresses to sections, and patches the relocation table — only now do la's hi and lo become real numbers. Symbols declared with `.globl` become visible to other files during this process.

Ripes does both steps implicitly (paste and run); gcc's `-c` and the link command expose them explicitly. Understanding this division of labor is the prerequisite for reading errors like "undefined symbol" or "relocation truncated".

## 9.5 Summary

- Pseudoinstructions are the assembler's shorthand service; they do not change the ISA or hardware cost — check the disassembly for the real expense.
- li/la/mv/not/neg/nop/j/jr/ret/beqz/bnez/bgt/ble are the most common group.
- Ripes and GNU as share mnemonics; they differ on pseudoinstruction boundaries and runtime conventions.
- Assembly handles intra-file addresses and the relocation table; linking handles section layout and back-patching; `.globl` controls symbol visibility.

## 9.6 Exercises

1. Type `li t0, 0x12345678` in Ripes, record the disassembly, and explain how the two instructions compose that constant.
2. Type `beqz t0, target` and `bnez`, compare their expansions, and explain the role of x0.
3. If a gcc cross toolchain is installed, assemble ch5-array-sum.s into a .o and inspect it with objdump -d; compare with the Ripes disassembly.
4. Explain: why does `la` use auipc (PC-relative) while large `li` constants use lui (absolute)? What is the benefit of position-independent code?

> Next chapter: the finale — re-examine every line of assembly written so far through the iron law T = IC × CPI × T_clk, and look at memory access patterns from the cache's perspective.
