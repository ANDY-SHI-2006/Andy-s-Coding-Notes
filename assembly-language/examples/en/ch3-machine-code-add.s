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
