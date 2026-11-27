# ch7-function-call.s — function call and return: main calls sum3(1,2,3) (expected output: 6)
.data
.text
.globl main
main:
    li   a0, 1          # 1st argument
    li   a1, 2          # 2nd argument
    li   a2, 3          # 3rd argument
    jal  ra, sum3       # call sum3, return address saved into ra
    li   a7, 1
    ecall               # print the return value (expected: 6)
    li   a7, 10
    ecall               # exit

sum3:
    add  t0, a0, a1     # t0 = a + b (t0 is a temporary register, free to clobber)
    add  a0, t0, a2     # place the return value in a0
    ret                 # ret = jalr x0, 0(ra), jump back to the caller
