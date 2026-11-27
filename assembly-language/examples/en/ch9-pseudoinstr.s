# ch9-pseudoinstr.s — runtime demo of common pseudoinstructions (expected output: 7, 42, -8, 7)
.data
arr: .word 42          # data for the la demo
.text
.globl main
main:
    li   t0, 7         # li: large constants expand into lui+addi
    mv   a0, t0        # mv: really addi a0, t0, 0
    li   a7, 1
    ecall              # print 7
    la   t1, arr       # la: really auipc+addi
    lw   a0, 0(t1)     # load arr[0]
    li   a7, 1
    ecall              # print 42
    not  t2, t0        # not: really xori t2, t0, -1
    mv   a0, t2
    li   a7, 1
    ecall              # print ~7 = -8
    neg  t3, t0        # neg: really sub t3, x0, t0
    sub  a0, x0, t3    # negated twice = original value
    li   a7, 1
    ecall              # print 7
    nop                # nop: really addi x0, x0, 0
    li   a7, 10
    ecall              # exit
