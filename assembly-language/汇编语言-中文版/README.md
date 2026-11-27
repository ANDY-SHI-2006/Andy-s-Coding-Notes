# 汇编语言 中文版

RISC-V 汇编语言自学笔记（RV32I 为主，涉及 M 扩展）。主线是**学会读写汇编**：从 ISA 概念、指令编码、寄存器与内存、分支循环、函数调用约定，一路到系统调用与性能视角的汇编分析。内容大量借鉴西湖大学《Computer System Architecture and Parallel Computing》（Fall 2026，Huan Wang）课程的课件与 Ripes 实验（[课程主页](https://huanwang.tech/csapc-26fall/index.html)），示例代码采用课程 kernel 风格，可直接粘贴进 [Ripes](https://ripes.dk/) 运行。

本文件夹与 `computer-architecture/` 的体系结构理论笔记互补：那边讲"为什么"（微架构、流水线、Cache 原理），这边练"怎么写"（指令、编码、汇编程序）。两 folder 相关章节互相设有链接。

## 目录

> 笔记持续更新中。

1. [汇编语言导论与 RISC-V 简介](01-汇编语言导论与RISC-V简介.md) — *ISA 与软硬件接口、RISC vs CISC、RISC-V 家族与扩展、Ripes 环境搭建*
2. [从 C 到汇编：编译基础](02-从C到汇编：编译基础.md) — *编译流程、gcc -S、一段 C 函数的汇编骨架阅读*
3. [指令格式与机器编码](03-指令格式与机器编码.md) — *R/I/S/B/U/J 六类格式、MIPS 对照、手工译码、伪指令的真身*
4. [寄存器与算术逻辑指令](04-寄存器与算术逻辑指令.md) — *x0–x31 与 ABI 名、算术/逻辑/移位/比较指令、立即数与伪指令*
5. [内存与寻址](05-内存与寻址.md) — *数据段与数据定义、la 的展开、load/store、偏移寻址与对齐*
6. [分支、跳转与循环](06-分支跳转与循环.md) — *条件分支、if/while/for 的汇编翻译、循环展开*
7. [函数与调用约定](07-函数与调用约定.md) — *jal/jalr、ra、参数与返回值、栈帧、递归*
8. [系统调用与 I/O](08-系统调用与IO.md) — *ecall 机制、Ripes/RARS 约定、与 Linux ABI 的差异*
9. [伪指令与汇编器](09-伪指令与汇编器.md) — *常用伪指令对照、Ripes 与 GNU as 差异、符号与链接基础*
10. [性能视角的汇编](10-性能视角的汇编.md) — *铁律 T = IC × CPI × T_clk、课程实验 kernel 精讲、stride 与 Cache*

## 图片

`../image/` 为两个语言版本共享的图片目录，用 Obsidian wikilink 引用（如 `![[riscv-r-type-format.png]]`）。

## 示例代码

`../examples/zh/` 为可运行的 RISC-V 汇编示例（`.s` 文件），注释为中文；英文版见 `../examples/en/`（代码相同、注释为英文）。示例统一采用课程实验约定的打印/退出序列（`li a7, 1` 打印整数、`li a7, 10` 退出），在 Ripes 中打开即可运行。章节正文中的代码块与 `examples/` 中的脚本保持一致。

## 课程来源

- 课程主页：https://huanwang.tech/csapc-26fall/index.html
- 主要借鉴讲次：lec2（编译基础）、lec3（指令格式）、lec6（ISA 设计）；实验 lab3–4（流水线与性能，kernel A-1~A-6）、lab5（Cache 参数扫描）
