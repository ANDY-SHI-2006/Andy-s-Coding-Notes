.data
value:
    .word 42

.text
.globl main
main:
    li   a0, 0x12345  # 装载大常数；在反汇编窗格观察展开
    li   a7, 1        # 系统调用1：打印整数
    ecall
    la   t0, value    # 取得value的地址，而不是读取其中的42
    nop               # 等价于addi x0, x0, 0
    li   a7, 10       # 系统调用10：退出程序
    ecall
