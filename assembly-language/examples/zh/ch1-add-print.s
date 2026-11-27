.text
.globl main
main:
    li   a0, 17       # 第一个加数
    li   a1, 25       # 第二个加数
    add  a0, a0, a1   # a0 = a0 + a1
    li   a7, 1        # 系统调用1：打印a0中的整数
    ecall
    li   a7, 10       # 系统调用10：退出程序
    ecall
