# ch7-function-call.s — 函数调用与返回：main 调用 sum3(1,2,3)（预期输出 6）
.data
.text
.globl main
main:
    li   a0, 1          # 第 1 个参数
    li   a1, 2          # 第 2 个参数
    li   a2, 3          # 第 3 个参数
    jal  ra, sum3       # 调用 sum3，返回地址存入 ra
    li   a7, 1
    ecall               # 打印返回值（预期 6）
    li   a7, 10
    ecall               # 退出

sum3:
    add  t0, a0, a1     # t0 = a + b（t0 是临时寄存器，随意使用）
    add  a0, t0, a2     # 返回值放入 a0
    ret                 # ret = jalr x0, 0(ra)，跳回调用处
