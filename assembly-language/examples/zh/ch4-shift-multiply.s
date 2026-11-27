.text
.globl main
main:
    li   t0, 9        # 原值x = 9
    slli t1, t0, 3    # 左移3位得到8x = 72
    sub  a0, t1, t0   # 8x - x = 7x = 63
    li   a7, 1        # 系统调用1：打印整数
    ecall
    li   a7, 10       # 系统调用10：退出程序
    ecall
