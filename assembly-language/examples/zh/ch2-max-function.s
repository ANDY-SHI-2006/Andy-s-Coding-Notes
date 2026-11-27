.text
.globl main
main:
    li   a0, 17       # 第一个参数：a0 = 17
    li   a1, 25       # 第二个参数：a1 = 25
    jal  ra, max      # 调用max，返回地址写入ra
    li   a7, 1        # 系统调用1：打印a0中的返回值
    ecall
    li   a7, 10       # 系统调用10：退出程序
    ecall

max:
    bge  a0, a1, max_done  # 若a0 >= a1，a0已经是最大值
    mv   a0, a1            # 否则把较大的a1放入返回值寄存器
max_done:
    ret                    # 返回到调用者
