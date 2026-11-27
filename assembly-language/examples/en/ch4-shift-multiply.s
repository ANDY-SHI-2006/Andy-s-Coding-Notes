.text
.globl main
main:
    li   t0, 9        # Original value x = 9
    slli t1, t0, 3    # Shift left by 3 bits to obtain 8x = 72
    sub  a0, t1, t0   # 8x - x = 7x = 63
    li   a7, 1        # System call 1: print integer
    ecall
    li   a7, 10       # System call 10: exit program
    ecall
