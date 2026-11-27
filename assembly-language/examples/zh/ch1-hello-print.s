.text
.globl main
main:
    li   a0, 42       # 把要打印的整数放入a0
    li   a7, 1        # 系统调用1：打印整数
    ecall             # 执行系统调用
    li   a7, 10       # 系统调用10：退出程序
    ecall             # 执行系统调用
