# ch6-loop-unroll.s — 循环展开 4 次（课程 lab3 kernel A-3 展开版，预期输出 499500）
.data
.text
.globl main
main:
    li   t0, 0          # i = 0
    li   t1, 1000       # 上界
    li   t2, 0          # sum = 0
loop:
    add  t2, t2, t0     # 每迭代 4 次累加、4 次自增，只有 1 次分支
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    add  t2, t2, t0
    addi t0, t0, 1
    blt  t0, t1, loop   # 分支数降为未展开版的 1/4
    mv   a0, t2
    li   a7, 1
    ecall               # 打印 sum = 0+1+...+999 = 499500
    li   a7, 10
    ecall               # 退出
