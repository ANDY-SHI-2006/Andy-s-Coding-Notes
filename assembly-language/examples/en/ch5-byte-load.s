# ch5-byte-load.s — sign vs zero extension with lb and lbu (expected output: -1 then 255)
.data
b: .byte 0xFF           # one byte in memory: 1111 1111
.text
.globl main
main:
    la   t0, b
    lb   a0, 0(t0)      # sign extension: 0xFF -> 0xFFFFFFFF (i.e. -1)
    li   a7, 1
    ecall               # print -1
    la   t0, b
    lbu  a0, 0(t0)      # zero extension: 0xFF -> 0x000000FF (i.e. 255)
    li   a7, 1
    ecall               # print 255
    li   a7, 10
    ecall               # exit
