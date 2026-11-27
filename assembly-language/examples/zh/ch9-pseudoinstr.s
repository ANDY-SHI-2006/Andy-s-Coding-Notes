# ch9-pseudoinstr.s — 常见伪指令的运行时演示（预期依次输出 7、42、-8、7）
.data
arr: .word 42          # 供 la 演示的数据
.text
.globl main
main:
    li   t0, 7         # li：大常数会展开成 lui+addi
    mv   a0, t0        # mv：真身是 addi a0, t0, 0
    li   a7, 1
    ecall              # 打印 7
    la   t1, arr       # la：真身是 auipc+addi
    lw   a0, 0(t1)     # 取 arr[0]
    li   a7, 1
    ecall              # 打印 42
    not  t2, t0        # not：真身是 xori t2, t0, -1
    mv   a0, t2
    li   a7, 1
    ecall              # 打印 ~7 = -8
    neg  t3, t0        # neg：真身是 sub t3, x0, t0
    sub  a0, x0, t3    # 取负的负 = 原值
    li   a7, 1
    ecall              # 打印 7
    nop                # nop：真身是 addi x0, x0, 0
    li   a7, 10
    ecall              # 退出
