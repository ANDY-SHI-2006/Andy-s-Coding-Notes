# ch8-io-demo.s — interactive I/O: read an integer, double it, print it (type 21 in the Ripes console to get 42)
.data
prompt: .string "input a number: "
.text
.globl main
main:
    la   a0, prompt
    li   a7, 4
    ecall               # print the prompt
    li   a7, 5
    ecall               # service 5: read an integer into a0
    add  a0, a0, a0     # double it
    li   a7, 1
    ecall               # print the result
    li   a7, 10
    ecall               # exit
