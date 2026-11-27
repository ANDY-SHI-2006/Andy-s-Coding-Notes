# ch5-array-sum.s — array definition, traversal and sum (expected output: 55)
.data
arr: .word 1, 2, 3, 4, 5, 6, 7, 8, 9, 10   # 10 elements
.text
.globl main
main:
    la   s1, arr        # s1 = &arr[0], base pointer
    li   t0, 10         # elements remaining
    li   t2, 0          # running sum
loop:
    lw   t6, 0(s1)      # t6 = arr[i] (base + offset addressing)
    add  t2, t2, t6     # sum += arr[i]
    addi s1, s1, 4      # advance pointer by one word (4 bytes)
    addi t0, t0, -1
    bnez t0, loop       # bnez is a pseudoinstruction for beq
    mv   a0, t2
    li   a7, 1
    ecall               # print integer (expected output: 55)
    li   a7, 10
    ecall               # exit
