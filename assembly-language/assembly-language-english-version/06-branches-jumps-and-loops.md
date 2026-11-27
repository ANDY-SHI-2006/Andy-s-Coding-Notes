# 6 Branches, Jumps and Loops

> Course source: borrows from lab 3 task 3.5 (kernel A-3 branch loops and loop unrolling, https://huanwang.tech/csapc-26fall/lab3-4-ripes.html).
> Goals: master conditional-branch and jump instructions, learn the translation patterns for if/else, while and for, and understand loop unrolling as the most basic optimization.

## 6.1 Conditional Branch Instructions

Conditional branches are the first tool for changing the order of execution: compare two registers and jump to a label when the condition holds. RV32I provides six:

| Instruction | Meaning | Notes |
|-------------|---------|-------|
| `beq rs1, rs2, L` | jump if equal | branch if equal |
| `bne rs1, rs2, L` | jump if not equal | branch if not equal |
| `blt rs1, rs2, L` | jump if less than | signed comparison |
| `bge rs1, rs2, L` | jump if greater or equal | signed comparison |
| `bltu` / `bgeu` | unsigned variants | compare as unsigned |

**There is no standalone bgt/ble**: write `blt rs2, rs1, L` (swap the operands) instead, and assemblers usually accept `bgt` as a pseudoinstruction.
The B-type immediate is only 12 bits (±4 KiB); when the jump target is too far the assembler reports an error, and an intermediate register plus `jal` is needed.

## 6.2 Unconditional Jumps

- `jal rd, L`: jump to L and store the return address (address of the next instruction) into rd; `j L` is its link-discarding pseudoinstruction (rd = x0)
- `jalr rd, imm(rs1)`: jump to rs1+imm, again storing the return address; `jr rs1` and `ret` (= `jalr x0, 0(ra)`) are its common pseudoinstruction forms
- These two instructions underlie function calls (Chapter 7) and long-range jumps

Branches and jumps pay a **flush penalty** in the pipeline: instructions fetched after a taken branch are discarded. This is the control hazard we will quantify in Chapter 10.

## 6.3 The if/else Translation Pattern

The core trick for translating C's `if (cond) { A } else { B }` is **inverting the condition**: use a branch to skip over the then-block and land in the else-block, with an unconditional jump at the end of the then-block to skip the else:

```asm
    # if (x > 5) y = 1; else y = 2;
    li   t2, 5
    ble  t0, t2, else   # jump to else when x <= 5 (inverted condition)
    li   t1, 1          # then: y = 1
    j    endif
else:
    li   t1, 2          # else: y = 2
endif:
```

Without an else it is even simpler: invert the condition and skip the then-block directly. See ch6-branch-loop.s for a complete runnable example.

## 6.4 The while and for Translation Patterns

Both `while` and `for` translate to a "check at top + body + jump back" structure; a `for` just concatenates initialization, condition and increment:

```asm
    # for (i = 1; i <= 100; i++) sum += i;
    li   t3, 1          # init: i = 1
    li   t4, 100        # upper bound
    li   t5, 0          # sum = 0
for:
    bgt  t3, t4, done   # condition: exit when i > 100
    add  t5, t5, t3     # body: sum += i
    addi t3, t3, 1      # step: i++
    j    for
done:
```

A `do-while` places the condition test at the **bottom** of the body (jumping back with `bne`), which naturally saves one jump — a small optimization when the loop is guaranteed to run at least once. The array traversal in Chapter 5 (a bnez counter) is the classic bottom-test loop.

## 6.5 Loop Unrolling

Every extra iteration of a loop pays for a "test + jump". **Loop unrolling** copies the loop body multiple times so one iteration does more work and the total branch count drops proportionally. Kernel A-3 from course lab 3 is the textbook example — summing 0 to 999: the rolled version executes 3 instructions per iteration including 1 branch; unrolled 4x it executes 9 instructions per iteration but still only 1 branch:

```asm
loop:
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    blt  t0, t1, loop
```

The cost of unrolling is larger code and a higher IC (instruction count); the benefit is fewer branch flushes and a lower CPI.
Chapter 10 will settle this account with the iron law T = IC × CPI × T_clk — how much IC and CPI each change, and where the total cycle savings come from.

## 6.6 Summary

- Six conditional branches beq/bne/blt/bge/bltu/bgeu; bgt/ble via swapped operands or pseudoinstructions.
- `jal`/`jalr` handle unconditional jumps and function calls; j/jr/ret are common pseudoinstruction forms.
- The if/else pattern: invert the condition + unconditional jump at the end of the then-block.
- while/for are top-test loops; do-while is a bottom-test loop.
- Loop unrolling trades IC for CPI — the most basic assembly-level optimization.

## 6.7 Exercises

1. Translate `if (a < b) max = b; else max = a;` into assembly and verify it in Ripes.
2. Write a do-while version of the 1..100 sum and compare its instruction count with the for version.
3. Unroll ch6-loop-unroll.s to 8 copies and verify the sum 0..999 is still 499500.
4. Write a loop that counts the negative numbers in an array (hint: compare against x0 with blt + a counter).

> Next chapter: how does a program decompose into functions? jal/jalr, the return-address register ra, stack frames and the calling convention take center stage.
