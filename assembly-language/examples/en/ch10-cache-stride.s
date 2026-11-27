# ch10-cache-stride.s — memory access patterns and cache: 16x16 matrix traversal stride experiment (course lab5 style)
# Stride 4 bytes (sequential) prints 2048; with a 64-byte stride the hit rate collapses and the run slows down
.data
matrix:                         # 16 x 16 words = 1 KB
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    .word 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
.text
.globl main
main:
    li   t3, 8          # repeat count: 8 passes over the array
outer:
    la   s1, matrix
    li   t0, 256        # element count 16x16
    li   t2, 0          # running sum
inner:
    lw   t6, 0(s1)
    add  t2, t2, t6
    addi s1, s1, 4      # stride 4 B (sequential). For stride 64 B, change this line to: addi s1, s1, 64
    addi t0, t0, -1
    bnez t0, inner
    addi t3, t3, -1
    bnez t3, outer
    mv   a0, t2
    li   a7, 1
    ecall               # print sum (stride 4: 256x8 = 2048)
    li   a7, 10
    ecall               # exit
