# ch8-io-demo.s — 交互 I/O：读入一个整数、翻倍后打印（Ripes 控制台输入，如输入 21 输出 42）
.data
prompt: .string "input a number: "
.text
.globl main
main:
    la   a0, prompt
    li   a7, 4
    ecall               # 打印提示语
    li   a7, 5
    ecall               # 服务号 5：读入一个整数到 a0
    add  a0, a0, a0     # 翻倍
    li   a7, 1
    ecall               # 打印结果
    li   a7, 10
    ecall               # 退出
