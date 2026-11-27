# ch5-byte-load.s — lb 与 lbu 的符号/零扩展对比（预期依次输出 -1 和 255）
.data
b: .byte 0xFF           # 内存中的一个字节：1111 1111
.text
.globl main
main:
    la   t0, b
    lb   a0, 0(t0)      # 有符号扩展：0xFF -> 0xFFFFFFFF（即 -1）
    li   a7, 1
    ecall               # 打印 -1
    la   t0, b
    lbu  a0, 0(t0)      # 零扩展：0xFF -> 0x000000FF（即 255）
    li   a7, 1
    ecall               # 打印 255
    li   a7, 10
    ecall               # 退出
