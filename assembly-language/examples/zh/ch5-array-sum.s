# ch5-array-sum.s — 数组定义、遍历求和并打印（预期输出 55）
.data
arr: .word 1, 2, 3, 4, 5, 6, 7, 8, 9, 10   # 10 个元素
.text
.globl main
main:
    la   s1, arr        # s1 = &arr[0]，基址指针
    li   t0, 10         # 剩余元素数
    li   t2, 0          # 累加和
loop:
    lw   t6, 0(s1)      # t6 = arr[i]（基址 + 偏移寻址）
    add  t2, t2, t6     # sum += arr[i]
    addi s1, s1, 4      # 指针后移一个字（4 字节）
    addi t0, t0, -1
    bnez t0, loop       # bnez 是 beq 的伪指令形式
    mv   a0, t2
    li   a7, 1
    ecall               # 打印整数（预期输出 55）
    li   a7, 10
    ecall               # 退出
