# 2 From C to Assembly: Compilation Basics

> Course source: Draws on the compilation pipeline and program representations in [Lecture 2: Numerical Representation & Compilation Basics](https://huanwang.tech/csapc-26fall/lec02.html).
> Chapter goal: Explain the four stages from C source to an executable, read simple RISC-V functions, and write, call, and return from a function in Ripes.

## 2.1 The Four Stages of Compilation

Chapter 1 drew the path from C to an executable as one chain. This chapter expands it into **preprocessing, compilation, assembly, and linking**. In everyday usage, “compiling a program with gcc” usually means asking the compiler driver to invoke these tools automatically rather than having one program perform every task.

### 2.1.1 What Each Stage Does

1. **Preprocessing**: Handles directives such as `#include`, `#define`, and conditional compilation, expanding headers and macros to produce intermediate text that is still C.
2. **Compilation**: Translates the preprocessed C code into assembly for the target ISA, normally stored in a `.s` file. Type checking, semantic analysis, and many optimizations also occur in this stage.
3. **Assembly**: The assembler translates mnemonics and pseudo-instructions in the `.s` file into machine code, producing a relocatable object file `.o`. Addresses of external functions may remain unresolved.
4. **Linking**: The linker combines object files and libraries, resolves symbolic references, arranges code and data, and produces an executable.

An object file is not “unfinished text.” It is a structured file containing machine code, symbol tables, and relocation information. Only after external symbols have been resolved and the entry point and runtime environment have been prepared can an operating system load and run the program.

### 2.1.2 Inspecting Each Stage with gcc

For a source file named `add.c`, the following commands preserve the output of every stage:

```bash
gcc -E add.c -o add.i    # Preprocess: produce expanded C text
gcc -S add.c -o add.s    # Compile: produce assembly code
gcc -c add.s -o add.o    # Assemble: produce a relocatable object file
gcc add.o -o add         # Link: produce an executable
```

`-E` stops after preprocessing, `-S` stops after generating assembly, and `-c` stops after producing an object file. The last command has none of these options, so it links. Running `gcc add.c -o add` directly makes the driver complete the entire pipeline internally.

Here `gcc` uses the default target configured for that compiler. Generating RISC-V code requires a RISC-V cross-compiler, such as `riscv64-unknown-elf-gcc` from an appropriate toolchain; ordinary x86-64 gcc produces x86-64 assembly with `gcc -S`. This chapter requires understanding the pipeline and reading the output, not installing a cross-toolchain.

## 2.2 Reading gcc -S Output

### 2.2.1 From a C Function to an Assembly Function

Consider two simple functions. `add` uses its parameters directly, while `add_twice` also defines two local variables:

```c
int add(int a, int b) {
    return a + b;
}

int add_twice(int a, int b) {
    int sum = a + b;
    int bias = 1;
    return sum + bias;
}
```

The RISC-V **Application Binary Interface (ABI)** specifies how functions exchange data. The RV32I conventions relevant to this chapter are:

| Register | ABI name | Role in function calls |
|----------|----------|------------------------|
| x10 | a0 | First integer argument; also holds the integer return value |
| x11 | a1 | Second integer argument |
| x12–x17 | a2–a7 | Further integer arguments; a7 also holds Ripes system-call numbers |
| x1 | ra | Return address: the location of the caller's next instruction |
| x2 | sp | Stack pointer, addressing the low end of the current stack frame |
| x8 | s0/fp | Callee-saved register, often used by compilers as a frame pointer |

To call `add(17, 25)`, the caller places 17 in `a0` and 25 in `a1`, then jumps to `add`. The callee computes the result, places it in `a0`, and jumps back to the address saved in `ra`. Arguments and return values do not travel automatically through variable names; they rely on register conventions shared by all functions.

### 2.2.2 -O0 Output: Stack Frames and Local Variables

The following RV32 assembly skeleton is close to the style of `gcc -O0 -S`. GCC versions may change register allocation, instruction order, and auxiliary pseudo-instructions, but the stack-frame structure common to unoptimized output remains the same:

```asm
.text
.globl add
.type  add, @function
add:
    addi sp, sp, -32    # Allocate a 32-byte stack frame
    sw   s0, 28(sp)     # Save the caller's s0
    addi s0, sp, 32     # Use s0 as the frame pointer
    sw   a0, -20(s0)    # Store argument a in a stack slot
    sw   a1, -24(s0)    # Store argument b in a stack slot
    lw   a4, -20(s0)    # Load a back
    lw   a5, -24(s0)    # Load b back
    add  a5, a4, a5     # Compute a+b
    mv   a0, a5         # Place the return value in a0
    lw   s0, 28(sp)     # Restore the caller's s0
    addi sp, sp, 32     # Release the stack frame
    jr   ra             # Return to the caller
.size  add, .-add

.globl add_twice
.type  add_twice, @function
add_twice:
    addi sp, sp, -32    # Allocate a 32-byte stack frame
    sw   s0, 28(sp)     # Save the caller's s0
    addi s0, sp, 32     # Establish the frame pointer
    sw   a0, -20(s0)    # Save argument a
    sw   a1, -24(s0)    # Save argument b
    lw   a4, -20(s0)
    lw   a5, -24(s0)
    add  a5, a4, a5
    sw   a5, -28(s0)    # Store local variable sum in a stack slot
    li   a5, 1
    sw   a5, -32(s0)    # Store local variable bias in a stack slot
    lw   a4, -28(s0)    # Read sum
    lw   a5, -32(s0)    # Read bias
    add  a5, a4, a5     # Compute sum+bias
    mv   a0, a5         # Return the result
    lw   s0, 28(sp)     # Restore s0
    addi sp, sp, 32     # Release the stack frame
    jr   ra
.size  add_twice, .-add_twice
```

Read this code in four groups:

1. **Entry**: The label names the function address, and `addi sp, sp, -32` grows the stack toward lower addresses to allocate space. The RISC-V ABI requires 16-byte stack alignment.
2. **Saving and establishing the frame**: Because the function is about to overwrite `s0`, it first saves the old value. `s0` then serves as a frame pointer so local variables can use stable negative offsets.
3. **Function body**: At `-O0`, parameters and local variables are typically placed in real stack slots and loaded whenever used. `sum` and `bias` occupy separate four-byte slots.
4. **Exit**: The result is written to `a0`, `s0` and `sp` are restored, and the function returns. Its caller observes the return value and an unchanged stack pointer.

Both functions are **leaf functions** because they do not call another function, so they do not need to save `ra`. If a function executes `jal` or `call`, the new call overwrites `ra`; a non-leaf function must therefore save its original return address on the stack when necessary.

### 2.2.3 ret, jr, and Returning from a Call

`ret` is not a separate hardware instruction. It is the pseudo-instruction `jalr x0, 0(ra)`: it jumps to the address in `ra` and uses `x0` as the destination, so no new return address is saved. The compiler output's `jr ra` has the same effect here; handwritten code commonly uses the clearer `ret`.

By contrast, `jal ra, add` jumps to `add` and writes the address of the instruction after the current one into `ra`. With ordinary fixed-length 32-bit instructions, this can be understood as the current `pc + 4`. With the compressed extension enabled, think of it as “the next instruction address” rather than mechanically assuming every instruction is four bytes long.

Function names are not the essence of calling and returning. The key is a set of three conventions: where arguments reside, where the result resides, and where execution continues afterward. Stack frames preserve local state, while register conventions transfer data between functions.

## 2.3 Compiler Optimization: -O0 and -O2

Optimization options change the compiler's code-generation strategy, not the C function's semantics or the target ISA's ABI. At a higher optimization level, the compiler sees that these parameters need not be stored in memory and that local variables can remain implicit in the computation, allowing it to generate the following short code:

```asm
add:
    add  a0, a0, a1     # a0 = a + b
    ret

add_twice:
    add  a0, a0, a1     # First obtain sum
    addi a0, a0, 1      # Then add bias, whose constant value is 1
    ret
```

Compared with the `-O0` version, this code has no stack frame, no save and restore of `s0`, and no repeated loads and stores for local variables. `-O0` emphasizes fast compilation and a structure that is easy to trace back to the source, making it useful for studying unoptimized mappings and debugging. `-O2` enables a broad set of standard optimizations and usually reduces instructions and memory accesses substantially. Actual output still depends on compiler version, target ISA, and the function itself.

“Optimized code is shorter” is only the visible symptom. The underlying cause is transformations such as constant propagation, register allocation, and elimination of unnecessary operations. When reading assembly, check the optimization level first; otherwise, it is easy to mistake `-O0` stack traffic for proof that every C local variable must reside in memory.

## 2.4 Writing and Calling a Function in Ripes

Ripes is a simulator: it executes RISC-V instructions directly and provides printing and exit services through `ecall`, so no operating system or C runtime library is required. Real RISC-V programs can instead be built with a cross-GCC and run on hardware or in an environment such as QEMU. Those toolchains are mentioned only for context and need not be installed for this chapter.

### 2.4.1 Writing add by Hand

The complete example below is [`ch2-add-function.s`](../examples/en/ch2-add-function.s). `main` acts as the caller by preparing arguments and invoking `add`, whose core computation matches the `-O2` output:

```asm
.text
.globl main
main:
    li   a0, 17       # First argument: a0 = 17
    li   a1, 25       # Second argument: a1 = 25
    jal  ra, add      # Call add and store the return address in ra
    li   a7, 1        # System call 1: print the return value in a0
    ecall
    li   a7, 10       # System call 10: exit program
    ecall

add:
    add  a0, a0, a1   # Return value: a0 = a0 + a1
    ret               # Pseudo-instruction: jalr x0, 0(ra)
```

When `jal ra, add` executes, `ra` points to the following `li a7, 1`. After `add` writes the sum to `a0` and executes `ret`, control returns to that print-preparation instruction. Because `add` neither calls another function nor overwrites a callee-saved register, it needs no stack frame.

In the Processor view, inspect three moments: before the call, when `a0=17` and `a1=25`; after entering `add`, when `ra` has changed; and after returning, when `a0=42` and the program counter is back in `main`. This connects abstract ABI conventions to visible machine state.

**Expected output**:

```text
42
```

### 2.4.2 Extension: A max Function with a Branch

The complete example below is [`ch2-max-function.s`](../examples/en/ch2-max-function.s), implementing `int max(int a, int b)`. The `bge` instruction performs a signed comparison, matching the comparison semantics of C `int` parameters:

```asm
.text
.globl main
main:
    li   a0, 17       # First argument: a0 = 17
    li   a1, 25       # Second argument: a1 = 25
    jal  ra, max      # Call max and store the return address in ra
    li   a7, 1        # System call 1: print the return value in a0
    ecall
    li   a7, 10       # System call 10: exit program
    ecall

max:
    bge  a0, a1, max_done  # If a0 >= a1, a0 is already the maximum
    mv   a0, a1            # Otherwise, move the larger a1 to the return register
max_done:
    ret                    # Return to the caller
```

If `a0 >= a1`, the branch jumps directly to `max_done`, and the original `a0` is already the return value. Otherwise, `mv a0, a1` copies the larger value into the return register. Both paths share the same `ret`, avoiding duplicated return code.

**Expected output**:

```text
25
```

## 2.5 Summary

This chapter connected C functions to machine-level execution:

- Preprocessing produces expanded C text, compilation produces `.s` assembly, assembly produces a `.o` object file, and linking resolves symbols and produces an executable.
- `gcc -E`, `-S`, and `-c` stop after preprocessing, compilation, and assembly respectively. The compiler toolchain determines its default target; generating code for a different target requires an appropriate cross-toolchain.
- The RISC-V ABI passes the first eight integer arguments in `a0`–`a7`, returns an ordinary integer in `a0`, records the return address in `ra`, and manages the stack with `sp`.
- `-O0` often creates explicit stack slots for parameters and locals, while `-O2` removes many unnecessary stack operations. Both must preserve the same observable program semantics.
- `jal ra, label` saves the next instruction address and jumps, while `ret` is equivalent to `jalr x0, 0(ra)`. Together they implement calls and returns.
- A leaf function does not necessarily need a stack frame. Whether `ra`, `s0`, and other registers must be saved depends on the function's operations and the ABI rules.

## 2.6 Exercises

1. Run `gcc -E`, `-S`, and `-c` separately on the same C file. Identify each output file type and explain why a `.o` file cannot be read usefully with only a text editor.
2. Without looking at the complete answer above, write RISC-V assembly for `int max(int a, int b)`, then compare it with `ch2-max-function.s`. Test inputs for `a > b`, `a = b`, and `a < b`.
3. Write `int sub(int a, int b)` by hand, and make `main` calculate and print `50 - 8`. Call the function with `jal` and return with `ret`.
4. Modify `ch2-add-function.s` so that `main` calls `add` twice: first to calculate `17 + 25`, then to add 8 to the first result. Consider which registers must be prepared again before each call.
5. Suppose a function saves only `ra` on entry and then calls another function. Why must it restore `ra` before returning? What behavior is most likely if it does not?
6. Compare the same function at `-O0` and `-O2`, identify the stack operations removed by optimization, and explain why deleting them does not change this example's result.

> Next chapter: [Chapter 3](03-instruction-formats-and-machine-encoding.md) dissects the R-type and other instruction formats, mapping register numbers, immediates, and opcodes onto fields in 32-bit machine code.
