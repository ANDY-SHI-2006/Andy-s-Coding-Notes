# ch6-branch-loop.s — if/else 与 for 循环的翻译演示（预期依次输出 1 和 5050）
.data
.text
.globl main
main:
    li   t0, 7          # x = 7
    # if (x > 5) y = 1; else y = 2;
    li   t2, 5
    ble  t0, t2, else   # x <= 5 则跳去 else（条件取反）
    li   t1, 1          # then 分支：y = 1
    j    endif
else:
    li   t1, 2          # else 分支：y = 2
endif:
    mv   a0, t1
    li   a7, 1
    ecall               # 打印 y（预期 1）
    # for (i = 1; i <= 100; i++) sum += i;
    li   t3, 1          # i = 1
    li   t4, 100        # 上界
    li   t5, 0          # sum = 0
for:
    bgt  t3, t4, done   # i > 100 退出
    add  t5, t5, t3     # sum += i
    addi t3, t3, 1      # i++
    j    for
done:
    mv   a0, t5
    li   a7, 1
    ecall               # 打印 sum（预期 5050）
    li   a7, 10
    ecall               # 退出
