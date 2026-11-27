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
