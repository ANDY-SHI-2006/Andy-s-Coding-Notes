# 8 System Calls and I/O

> Course source: the ecall convention used throughout the Ripes/RARS course-lab code (https://huanwang.tech/csapc-26fall/lab3-4-ripes.html; every course kernel prints and exits through it).
> Goals: understand the ecall mechanism, master the Ripes/RARS print/read service numbers, know how they differ from the real Linux ABI, and avoid carrying simulator habits onto real hardware.

## 8.1 The ecall Mechanism

A user program cannot touch hardware directly — printing a character is really writing to a UART/screen, which belongs to the operating system (or the simulator). **ecall** (environment call) is the only entry through which a user program requests services from the execution environment: when ecall executes, the processor traps into the environment, dispatches to a service according to the **service number** in register **a7**, and passes arguments/return values through the ABI registers.

That is what the last two lines of every example so far — `li a7, 10` + `ecall` — mean: "request service 10: exit."

## 8.2 Common Ripes/RARS Services

Ripes is compatible with the RARS ecall convention, which all examples in these notes use:

| Number (a7) | Name | Arguments | Description |
|-------------|------|-----------|-------------|
| 1 | print_int | a0 = integer | print signed decimal |
| 4 | print_string | a0 = string address | print a NUL-terminated string |
| 5 | read_int | — | read an integer into a0 |
| 10 | exit | — | exit immediately |
| 11 | print_char | a0 = character | print a single character |

See the RARS documentation for the full list; the course labs only need 1 and 10. Note that print_int prints **signed** numbers (negatives with a minus sign) — pair this with the sign/zero extension knowledge from Chapter 5.

## 8.3 Example: Printing a String

ch8-print-string.s shows the three ingredients of printing a string: a `.string` directive defining NUL-terminated data, `la` putting the address into a0, and service 4 triggering the print:

```asm
    la   a0, msg        # a0 = address of the string
    li   a7, 4          # service 4: print string
    ecall
```

ch8-io-demo.s goes further: it prints a prompt, reads an integer from the Ripes console with service 5, doubles it and prints the result. Type a number into the Console pane at the bottom to interact.

## 8.4 The Ripes/RARS Convention vs the Linux ABI

This is the most important reminder in the chapter: **Ripes' ecall service numbers are a simulator convention, not real Linux system calls**. On a real RISC-V Linux machine the rules are entirely different:

| Operation | Ripes/RARS | Linux ABI |
|-----------|-----------|-----------|
| print integer | a7=1, a0=value | no such service; use a7=64 (write) plus hand formatting |
| exit | a7=10 | a7=93, a0=exit code |
| print string | a7=4 | a7=64 with a0=fd, a1=buf, a2=len |

So the examples in these notes **run only in Ripes/RARS**. To print on real Linux, a program must go through the gcc toolchain, link a runtime and call libc's printf, or use the write syscall and convert numbers to strings itself — which is exactly the homework of Chapter 9 and the toolchain world.

## 8.5 Summary

- ecall is the entry for requesting environment services; the service number goes in a7, arguments/returns in ABI registers.
- Common Ripes/RARS services: 1 print integer, 4 print string, 5 read integer, 10 exit, 11 print character.
- The Ripes convention ≠ the Linux ABI: different numbers, printing needs manual formatting; real programs go through the toolchain + libc.

## 8.6 Exercises

1. Modify ch8-print-string.s to print two different strings on separate lines.
2. Use service 5 to read two integers and print their sum and difference.
3. Write a program that prints -1 in two ways: `li a0, -1` versus loading a `0xFF` byte with `lbu`, and observe how print_int differs (echoing Chapter 5).
4. Look up service 8 (read_string) in the RARS docs, write a program that reads a line and echoes it back.

> Next chapter: a roundup of pseudoinstructions and assembler internals — Ripes vs GNU as syntax, symbol resolution and linking.
