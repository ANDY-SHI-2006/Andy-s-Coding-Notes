# ch7-recursion.s — recursion: fib(10) (pure RV32I, no M extension; expected output: 55)
.data
.text
.globl main
main:
    li   a0, 10         # n = 10
    jal  ra, fib
    li   a7, 1
    ecall               # print fib(10) = 55
    li   a7, 10
    ecall               # exit

fib:
    addi sp, sp, -12    # open a 12-byte stack frame
    sw   ra, 8(sp)      # save the return address (a non-leaf function must save ra)
    sw   a0, 4(sp)      # save n
    li   t0, 2
    blt  a0, t0, base   # n < 2: return n directly
    addi a0, a0, -1
    jal  ra, fib        # a0 = fib(n-1)
    sw   a0, 0(sp)      # stash fib(n-1)
    lw   a0, 4(sp)      # reload n
    addi a0, a0, -2
    jal  ra, fib        # a0 = fib(n-2)
    lw   t1, 0(sp)      # reload fib(n-1)
    add  a0, a0, t1     # a0 = fib(n-1) + fib(n-2)
    lw   ra, 8(sp)      # restore ra
    addi sp, sp, 12     # tear down the frame
    ret
base:
    lw   ra, 8(sp)      # the base case must also restore ra and tear down the frame
    addi sp, sp, 12
    ret
