# ch6-loop-unroll.s — loop unrolled 4x (course lab3 kernel A-3, unrolled version; expected output: 499500)
.data
.text
.globl main
main:
    li   t0, 0          # i = 0
    li   t1, 1000       # upper bound
    li   t2, 0          # sum = 0
loop:
    add  t2, t2, t0     # 4 accumulations and 4 increments per iteration, only 1 branch
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    blt  t0, t1, loop   # branch count reduced to 1/4 of the unrolled version
    mv   a0, t2
    li   a7, 1
    ecall               # print sum = 0+1+...+999 = 499500
    li   a7, 10
    ecall               # exit
