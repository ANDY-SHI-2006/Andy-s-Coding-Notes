.text
.globl main
main:
    li   t1, 6        # t1 = x6，作为第一个源操作数
    li   t2, 7        # t2 = x7，作为第二个源操作数
    add  t0, t1, t2   # t0 = x5；机器码应为0x007302B3
    mv   a0, t0       # 把结果送入打印参数寄存器
    li   a7, 1        # 系统调用1：打印整数
    ecall
    li   a7, 10       # 系统调用10：退出程序
    ecall
