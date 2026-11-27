# ch8-print-string.s — print a string (expected output: Hello, RISC-V!)
.data
msg: .string "Hello, RISC-V!\n"   # .string appends a trailing \0
.text
.globl main
main:
    la   a0, msg        # a0 = address of the string
    li   a7, 4          # service 4: print a NUL-terminated string
    ecall               # print Hello, RISC-V!
    li   a7, 10
    ecall               # exit
