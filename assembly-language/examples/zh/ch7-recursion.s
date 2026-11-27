# ch7-recursion.s — 递归函数：fib(10)（纯 RV32I，不用 M 扩展，预期输出 55）
.data
.text
.globl main
main:
    li   a0, 10         # n = 10
    jal  ra, fib
    li   a7, 1
    ecall               # 打印 fib(10) = 55
    li   a7, 10
    ecall               # 退出

fib:
    addi sp, sp, -12    # 开栈帧：12 字节
    sw   ra, 8(sp)      # 保存返回地址（非叶子函数必须保存 ra）
    sw   a0, 4(sp)      # 保存 n
    li   t0, 2
    blt  a0, t0, base   # n < 2：直接返回 n
    addi a0, a0, -1
    jal  ra, fib        # a0 = fib(n-1)
    sw   a0, 0(sp)      # 暂存 fib(n-1)
    lw   a0, 4(sp)      # 取回 n
    addi a0, a0, -2
    jal  ra, fib        # a0 = fib(n-2)
    lw   t1, 0(sp)      # 取回 fib(n-1)
    add  a0, a0, t1     # a0 = fib(n-1) + fib(n-2)
    lw   ra, 8(sp)      # 恢复 ra
    addi sp, sp, 12     # 销毁栈帧
    ret
base:
    lw   ra, 8(sp)      # 基准情形也要恢复 ra 并销毁栈帧
    addi sp, sp, 12
    ret
