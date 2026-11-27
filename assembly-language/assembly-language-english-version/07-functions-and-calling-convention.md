# 7 Functions and the Calling Convention

> Course source: the calling convention as used in the Ripes/RARS course-lab code (https://huanwang.tech/csapc-26fall/lab3-4-ripes.html).
> Goals: master call/return with jal and jalr, argument passing via a0–a7, caller/callee-saved register rules, stack-frame open/teardown, and write multi-function and recursive programs.

## 7.1 Calling and Returning: jal and ra

A function call is performed by `jal` (jump and link): it writes the **return address** (the address of the instruction after jal) into `ra` (x1), then jumps to the function entry. Returning uses `ret`, a pseudoinstruction for `jalr x0, 0(ra)` — jumping back to the address stored in ra:

```asm
    jal  ra, sum3       # call: ra = address of next instruction, jump to sum3
    # ...execution continues here after return...
sum3:
    # function body; return value goes in a0
    ret                 # jump back to ra
```

Key point: there is only one ra. A **non-leaf function** (one that itself makes calls) must save ra to the stack before overwriting it — otherwise a nested call destroys the return address and the program can never come back.

## 7.2 Arguments and Return Values: a0–a7

The RISC-V ABI convention: arguments go into a0–a7 in order, and the return value goes into a0. Extra arguments are passed on the stack; a 64-bit return value uses the register pair a0+a1. See ch7-function-call.s for main calling sum3(1, 2, 3) and printing the returned 6.

## 7.3 Register Save Rules

The 32 registers are divided by convention into two camps — **decide which registers your function will touch before writing it**:

| Class | Registers | Rule |
|-------|-----------|------|
| Temporary (caller-saved) | t0–t6, a0–a7 | caller's responsibility: the callee may clobber freely |
| Saved (callee-saved) | s0–s11 | callee's responsibility: save to stack before use, restore before return |
| Special | ra, sp | ra is saved by whoever overwrites it; sp must stay balanced |

Practical corollaries: if a function needs an s-register for intermediate state, push the old value on entry and pop it before return; using only t-registers requires no saving at all. Once ra is about to be overwritten by another `jal` (non-leaf), it must be saved on the stack.

## 7.4 The Stack and Stack Frames

The stack grows toward low addresses and **sp (x2) always points to the top**. Opening a frame on entry and tearing it down on exit is a fixed ritual:

```asm
func:
    addi sp, sp, -16    # open a 16-byte frame
    sw   ra, 12(sp)     # save ra
    sw   s0, 8(sp)      # save the s-register in use
    # ...function body...
    lw   s0, 8(sp)      # restore (pop in reverse order of pushing)
    lw   ra, 12(sp)
    addi sp, sp, 16     # tear down: sp must return to its entry value
    ret
```

![[stack-frame-layout.png]]

Frame sizes should be 16-byte aligned (ABI requirement). An unbalanced sp (frame opened but not closed) is the sneakiest bug — the program usually crashes a few steps later for no obvious reason.

## 7.5 Leaf Functions and Recursion

A **leaf function** makes no further calls, needs no ra saving and is the cheapest kind — sum3 in ch7-function-call.s is one. Recursion is the classic non-leaf case: ch7-recursion.s implements fib in pure RV32I (no mul from the M extension), demonstrating a complete frame that saves ra, saves n, and stashes intermediate results; fib(10) prints 55. Single-step it in Ripes and watch sp fall and rise, and the frames appear and vanish in the memory pane.

## 7.6 Summary

- `jal` stores the return address in ra and jumps; `ret` = `jalr x0, 0(ra)`.
- Arguments in a0–a7, return value in a0; t/a are caller-saved, s is callee-saved, ra and sp are maintained by the function itself.
- Open a frame = decrement sp, save as needed; tear down = restore in reverse, add sp back — sp must stay balanced.
- Leaf functions are cheapest; recursion stores each level's state in frames.

## 7.7 Exercises

1. Write a non-leaf function max3(a,b,c) that internally calls the max from Chapter 6's exercise, and feel the ra saving.
2. Modify ch7-recursion.s to compute fib(15)=610 and locate some frame's n in the Ripes memory pane.
3. Write a function using s0 for intermediate state, deliberately leave the frame unbalanced, and watch what error Ripes reports.
4. Implement recursive factorial fact(n) (n ≤ 12 avoids overflow; hint: needs mul from the M extension — check the M extension box in Ripes).

> Next chapter: how does a program interact with the outside world? The ecall system call and Ripes' print/read services.
