# 1 Introduction to Assembly Language and RISC-V

> Course source: Draws on the separation of software and hardware through the ISA in [Lecture 1](https://huanwang.tech/csapc-26fall/lec01.html), and on ISA design, RISC, and CISC in [Lecture 6](https://huanwang.tech/csapc-26fall/lec06.html).
> Chapter goal: Understand how assembly language relates to the ISA, become familiar with RISC-V, and run a first assembly program in Ripes.

## 1.1 What Is Assembly Language?

### 1.1.1 The ISA as a Contract Between Software and Hardware

An **Instruction Set Architecture (ISA)** is the processor abstraction visible to software. It specifies instructions, registers, data types, addressing modes, exceptions, and related behavior, but it does not dictate the circuits used inside a processor. The same ISA can have low-cost, low-power, or high-performance implementations; machine-language programs remain compatible as long as every implementation honors the same contract.

In 1964, IBM System/360 applied this idea to a family of compatible computers. Systems at different prices and performance levels shared an ISA, so software did not have to be rewritten for every hardware implementation. The clear division of labor among operating systems, compilers, and processors still rests on this interface today.

The ISA separates “what a program asks the machine to do” from “how the machine does it internally.” The former is architecture; the latter is microarchitecture. For example, the ISA defines the semantics of a multiply instruction, while the number of pipeline stages and the area devoted to the multiplier are microarchitectural choices.

### 1.1.2 Assembly Language and High-Level Languages

Machine code consists of binary bit patterns executed directly by a processor. **Assembly language** expresses those instructions with mnemonics, register names, and labels, providing a human-readable representation of the ISA. An assembler translates assembly statements into machine code, and a linker combines object files and libraries into an executable.

Assembly language is normally tied to a particular ISA, so RISC-V assembly cannot run unchanged on an x86 processor. A high-level language instead lets a compiler handle abstractions such as loops, functions, and data structures. For C, a simplified translation chain looks like this:

```text
C source → compiler → assembly code → assembler → machine-code object file → linker → executable
```

We study assembly not because every program should be handwritten in instructions, but because it reveals how high-level statements map onto registers, memory, and branches. This knowledge helps us reason about performance, debug low-level problems, and turn the ISA from an abstract term into something concrete.

## 1.2 RISC and CISC: Two Design Philosophies

**RISC** (Reduced Instruction Set Computer) favors a relatively small, regular set of simple instructions and emphasizes register operations and pipeline efficiency. **CISC** (Complex Instruction Set Computer) traditionally provides a richer set of more complex instructions so that fewer instructions can express high-level operations. These are ISA design philosophies, not a simple rule for ranking the speed of modern processors.

| Dimension | RISC | CISC |
|-----------|------|------|
| Instruction length | Usually fixed; base RISC-V instructions are 32 bits, while the compressed extension adds 16-bit instructions | Often variable; x86 instructions range from one byte to more than ten bytes |
| General-purpose registers | Usually numerous and uniform; RV32I has 31 general-purpose registers plus the hard-wired-zero x0 | Traditionally fewer; x86-64 has 16 general-purpose registers |
| Memory access | Usually load-store: only loads and stores access data memory | Many arithmetic instructions can directly use a memory operand |
| Addressing modes | Usually few and simple | Usually numerous, with combinations of base, index, scale, and displacement |
| Instruction role | Each instruction performs a relatively single-purpose operation; complex work uses several instructions | One instruction can perform a relatively complex operation |
| Representative ISAs | RISC-V, ARM, MIPS | x86, x86-64 |

A load-store architecture separates memory access from computation. To add two variables held in memory, for example, a RISC-V program first uses `lw` to load them into registers, then executes `add`, and finally uses `sw` to store the result. Some x86 `add` instructions can instead take a memory operand directly.

Real processors borrow ideas from both approaches. Modern x86 processors often translate complex instructions into simpler internal micro-operations, while RISC-V uses the C extension to improve code density. The table therefore describes typical ISA characteristics, not absolute claims about internal implementations or performance.

## 1.3 The RISC-V Family

RISC-V is an open ISA standard that originated at the University of California, Berkeley, and is now maintained by RISC-V International. Anyone can design a processor from the public specification without paying a license fee for the ISA itself. The instruction set standard is open; individual processor implementations may still be open-source or commercial products.

### 1.3.1 Modular Names: A Base ISA Plus Extensions

RISC-V has a modular design. `RV32` and `RV64` denote 32-bit and 64-bit base integer architectures, with register width among their main differences. Letter suffixes identify instruction extensions. Teaching systems, embedded devices, and large applications can select different combinations from the same family.

| Name | Meaning | Typical use |
|------|---------|-------------|
| I | Base integer ISA | Integer arithmetic, loads/stores, branches, and jumps; the essential foundation |
| M | Integer multiplication and division | Multiplication, division, and remainder operations |
| A | Atomic operations | Multicore synchronization, locks, and lock-free data structures |
| F | Single-precision floating point | 32-bit floating-point arithmetic |
| D | Double-precision floating point | 64-bit floating-point arithmetic; depends on F |
| C | Compressed instructions | Improves code density with 16-bit instructions |
| V | Vector extension | Data-parallel vector computation |

For example, `RV32IM` means the 32-bit base integer ISA plus multiplication and division. `RV64GC` is one common name for a general-purpose 64-bit configuration: `G` abbreviates a group of general-purpose extensions, and `C` denotes compressed instructions. When reading processor documentation, check the complete extension list rather than relying only on “64-bit.”

### 1.3.2 Why We Start with RV32I

The first two chapters use **RV32I**. Its 32-bit registers make bit patterns easy to inspect, and its base instructions cover arithmetic, memory, branches, and function calls without the distraction of floating-point or vector details. Later chapters gradually introduce other extensions.

RISC-V is used in teaching, microcontrollers, embedded devices, and high-performance computing research. Open-source cores, commercial chips, compilers, and simulators form a growing ecosystem.

## 1.4 Development Environment: Ripes

**Ripes** is a graphical RISC-V simulator and visualization tool. It places an editor, disassembly, registers, memory, and the processor pipeline in one interface, making it ideal for observing how each instruction changes machine state. This chapter requires neither physical hardware nor a complete compiler toolchain.

### 1.4.1 Web and Desktop Versions

The easiest starting point is the [Ripes web version](https://ripes.dk/): open it in a browser with zero installation. For the desktop version, download a package from the [v2.2.6 GitHub Releases page](https://github.com/mortbopet/Ripes/releases/tag/v2.2.6). If the desktop and browser interfaces differ slightly, focus on the core editor, processor, and memory views.

The macOS desktop version currently has a known issue that can prevent the processor model from being switched correctly. macOS users should therefore prefer the web version and avoid spending time on this environment problem.

### 1.4.2 A Tour of the Interface

When you first open Ripes, identify these areas:

1. **Editor**: Enter assembly source and assemble or run it; error messages help locate syntax and label problems.
2. **Processor**: Select a processor model and inspect registers and execution state. For RV32I, choose a 32-bit model; a single-cycle model is easiest to follow instruction by instruction.
3. **Memory**: Inspect the representation of instructions and data in memory. This view will be used frequently for loads, stores, and the stack.
4. **Cache**: Observe cache behavior. The short programs in this chapter do not require changes to the cache configuration.
5. **Disassembly pane**: Compare source code with the instructions accepted by the simulator and see how pseudo-instructions such as `li`, `mv`, and `ret` are expanded.

Ripes can directly execute `ecall` system calls while displaying register and memory changes. If a program produces an unexpected result, single-step through it and inspect each change instead of repeatedly rewriting the entire program.

## 1.5 A First Assembly Program

### 1.5.1 Print an Integer and Exit

The complete example below is [`ch1-hello-print.s`](../examples/en/ch1-hello-print.s). It places the integer 42 in argument register `a0`, asks the simulator to print that integer, and then exits normally:

```asm
.text
.globl main
main:
    li   a0, 42       # Place the integer to print in a0
    li   a7, 1        # System call 1: print integer
    ecall             # Execute the system call
    li   a7, 10       # System call 10: exit program
    ecall             # Execute the system call
```

Read this minimal program line by line:

- `.text` declares that the following contents belong to the instruction or text segment.
- `.globl main` declares the `main` label as a global symbol so that tools can identify the program entry point.
- `main:` defines a label, which names the address of the next instruction; the label itself is not an instruction.
- `li a0, 42` is the “load immediate” pseudo-instruction, placing 42 in `a0`. The Ripes/RARS print-integer system call reads its value from `a0`.
- `li a7, 1` places system-call number 1 in `a7`, and the following `ecall` invokes the print-integer service.
- The final two lines place number 10 in `a7` and execute `ecall` again, exiting instead of continuing into whatever follows in memory.

Here `a0` and `a7` are RISC-V ABI register names corresponding to `x10` and `x17`. The assembler expands `li` into one or more real instructions. In small programs we can first use it to express intent, then inspect its expansion in the disassembly pane.

**Expected output**:

```text
42
```

### 1.5.2 Extension: Print the Sum of Two Integers

The complete example below is [`ch1-add-print.s`](../examples/en/ch1-add-print.s). The instruction `add a0, a0, a1` adds `a0` and `a1` and writes the result back to `a0`, so the print service still receives its argument in the same register:

```asm
.text
.globl main
main:
    li   a0, 17       # First addend
    li   a1, 25       # Second addend
    add  a0, a0, a1   # a0 = a0 + a1
    li   a7, 1        # System call 1: print the integer in a0
    ecall
    li   a7, 10       # System call 10: exit program
    ecall
```

After `add` executes, `a0` changes from 17 to 42 while `a1` remains 25. This example shows the basic rhythm of an assembly program: prepare data in registers, perform an operation, and pass the result to the next instruction or system call according to a convention.

**Expected output**:

```text
42
```

## 1.6 Summary

This chapter approached assembly language through the software–hardware interface and established a first set of essential concepts:

- The ISA defines instructions and state visible to software, while the microarchitecture determines how that behavior is implemented. Their separation allows software compatibility and hardware innovation to proceed together.
- Assembly language is a human-readable representation of an ISA. An assembler converts it to machine code, and high-level-language programs normally pass through compilation and assembly stages as well.
- RISC and CISC represent different ISA design philosophies. Load-store access, instruction length, and addressing modes are important distinctions, but they do not by themselves determine modern processor performance.
- RISC-V is a modular family built from a base integer ISA and optional extensions; this course begins with RV32I.
- Ripes provides a visual environment for editing, running, and single-stepping. `ecall` number 1 prints the integer in `a0`, while number 10 exits the program.
- `li` is a pseudo-instruction, a label does not occupy an instruction slot, and register values change in precise ways as instructions execute.

## 1.7 Exercises

1. Explain the difference between an ISA and a microarchitecture in your own words, and give an example of “the same ISA, different microarchitectures.”
2. Modify `ch1-hello-print.s` to print 20 and then 22. Before the second print, why is it safer to set `a7` again in addition to changing `a0`?
3. Modify `ch1-add-print.s` to calculate and print `100 + 23`. Then replace the addition with `sub a0, a0, a1`; predict and verify the output.
4. Inspect the expansion of `li` in the Ripes disassembly pane. Try both a very small and a very large immediate, and record whether the assembler emits different numbers of instructions.
5. `nop` is defined as the pseudo-instruction `addi x0, x0, 0`. Explain why it is still an instruction even though it “does not change general-purpose register state,” and describe what happens to the program counter.
6. Decide whether this claim is true and justify your answer: because RISC-V is an open ISA, the internal design of every RISC-V processor must be published.

> Next chapter: [Chapter 2](02-from-c-to-assembly-compilation-basics.md) follows preprocessing, compilation, assembly, and linking, compares C functions with RISC-V assembly, and explains arguments, return values, and stack frames.
