# ch8-print-string.s — 打印字符串（预期输出 Hello, RISC-V!）
.data
msg: .string "Hello, RISC-V!\n"   # .string 自动追加 \0 结尾
.text
.globl main
main:
    la   a0, msg        # a0 = 字符串地址
    li   a7, 4          # 服务号 4：打印以 \0 结尾的字符串
    ecall               # 打印 Hello, RISC-V!
    li   a7, 10
    ecall               # 退出
