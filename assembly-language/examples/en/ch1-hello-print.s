.text
.globl main
main:
    li   a0, 42       # Place the integer to print in a0
    li   a7, 1        # System call 1: print integer
    ecall             # Execute the system call
    li   a7, 10       # System call 10: exit program
    ecall             # Execute the system call
