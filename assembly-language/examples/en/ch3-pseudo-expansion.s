.data
value:
    .word 42

.text
.globl main
main:
    li   a0, 0x12345  # Load a large constant; inspect its expansion in disassembly
    li   a7, 1        # System call 1: print integer
    ecall
    la   t0, value    # Obtain the address of value, not the 42 stored there
    nop               # Equivalent to addi x0, x0, 0
    li   a7, 10       # System call 10: exit program
    ecall
