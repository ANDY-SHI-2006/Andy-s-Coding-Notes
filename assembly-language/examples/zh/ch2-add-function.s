.text
.globl main
main:
    li   a0, 17       # 第一个参数：a0 = 17
    li   a1, 25       # 第二个参数：a1 = 25
    jal  ra, add      # 调用add，返回地址写入ra
    li   a7, 1        # 系统调用1：打印a0中的返回值
    ecall
    li   a7, 10       # 系统调用10：退出程序
    ecall

add:
    add  a0, a0, a1   # 返回值：a0 = a0 + a1
    ret               # 伪指令：jalr x0, 0(ra)
