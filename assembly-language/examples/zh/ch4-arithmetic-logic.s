.text
.globl main
main:
    li   t0, 20       # 第一个操作数
    li   t1, 6        # 第二个操作数
    add  a0, t0, t1   # 加法：20 + 6 = 26
    li   a7, 1
    ecall
    sub  a0, t0, t1   # 减法：20 - 6 = 14
    li   a7, 1
    ecall
    and  a0, t0, t1   # 按位与：20 & 6 = 4
    li   a7, 1
    ecall
    or   a0, t0, t1   # 按位或：20 | 6 = 22
    li   a7, 1
    ecall
    xor  a0, t0, t1   # 按位异或：20 ^ 6 = 18
    li   a7, 1
    ecall
    addi a0, t0, -5   # 立即数加法：20 + (-5) = 15
    li   a7, 1
    ecall
    li   a7, 10       # 退出程序
    ecall
