# ch6-branch-loop.s — translation demo of if/else and a for loop (expected output: 1 then 5050)
.data
.text
.globl main
main:
    li   t0, 7          # x = 7
    # if (x > 5) y = 1; else y = 2;
    li   t2, 5
    ble  t0, t2, else   # jump to else if x <= 5 (inverted condition)
    li   t1, 1          # then branch: y = 1
    j    endif
else:
    li   t1, 2          # else branch: y = 2
endif:
    mv   a0, t1
    li   a7, 1
    ecall               # print y (expected: 1)
    # for (i = 1; i <= 100; i++) sum += i;
    li   t3, 1          # i = 1
    li   t4, 100        # upper bound
    li   t5, 0          # sum = 0
for:
    bgt  t3, t4, done   # exit when i > 100
    add  t5, t5, t3     # sum += i
    addi t3, t3, 1      # i++
    j    for
done:
    mv   a0, t5
    li   a7, 1
    ecall               # print sum (expected: 5050)
    li   a7, 10
    ecall               # exit
