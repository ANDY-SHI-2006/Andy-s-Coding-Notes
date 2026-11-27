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
