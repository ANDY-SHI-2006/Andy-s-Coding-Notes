# ch10-dep-chain.s — course lab3 kernel A-1, compact: ALU dependency chain (expected output: 214)
# Run on RV32_5S in Ripes to see forwarding paths (green dots); on RV32_5S_NO_FW_HZ the result is wrong
.data
.text
.globl main
main:
    li   t0, 100        # t0 = 100
    li   t1, 7          # t1 = 7
    add  t3, t0, t1     # t3 = 107   RAW on t0, t1
    sub  t4, t3, t1     # t4 = 100   RAW on t3
    add  t5, t4, t3     # t5 = 207   RAW on t4, t3
    add  t6, t5, t1     # t6 = 214   RAW on t5
    mv   a0, t6
    li   a7, 1
    ecall               # print 214
    li   a7, 10
    ecall               # exit
