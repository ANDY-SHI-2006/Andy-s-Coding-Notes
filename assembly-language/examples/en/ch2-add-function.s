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
