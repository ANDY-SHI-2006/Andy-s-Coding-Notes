# ch10-dep-chain.s — 课程 lab3 kernel A-1 精简版：ALU 依赖链（预期输出 214）
# 在 Ripes 的 RV32_5S 上运行可观察转发线（绿点）；切换 RV32_5S_NO_FW_HZ 会看到错误结果
.data
.text
.globl main
main:
    li   t0, 100        # t0 = 100
    li   t1, 7          # t1 = 7
    add  t3, t0, t1     # t3 = 107   RAW 依赖 t0, t1
    sub  t4, t3, t1     # t4 = 100   RAW 依赖 t3
    add  t5, t4, t3     # t5 = 207   RAW 依赖 t4, t3
    add  t6, t5, t1     # t6 = 214   RAW 依赖 t5
    mv   a0, t6
    li   a7, 1
    ecall               # 打印 214
    li   a7, 10
    ecall               # 退出
