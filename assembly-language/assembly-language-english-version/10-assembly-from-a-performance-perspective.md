# 10 Assembly from a Performance Perspective

> Course source: labs 3–4 (pipeline hazards and performance measurement, kernels A-1 to A-6) and lab5 (cache parameter sweeps, https://huanwang.tech/csapc-26fall/lab3-4-ripes.html, https://huanwang.tech/csapc-26fall/lab5-ripes-cache.html).
> Goals: re-examine every piece of assembly written so far through the iron law T = IC × CPI × T_clk; understand how dependencies, unrolling, ISA extensions and access patterns move the performance terms; connect to the pipelining and cache chapters of the computer-architecture notes.

## 10.1 The Iron Law: T = IC × CPI × T_clk

The core formula of course lab 4, and the master ledger for evaluating any optimization:

**Program time T = IC (instruction count) × CPI (cycles per instruction on average) × T_clk (clock period)**

Who owns each term: IC belongs to the **algorithm and compiler** (loop unrolling, software vs hardware multiply), CPI belongs to the **microarchitecture** (forwarding, interlocks, branch prediction), and T_clk belongs to **process technology and pipeline depth**. Every "optimization" can be filed into one of these slots — which finally answers the loop-unrolling question left open in Chapter 6.

## 10.2 Dependency Chains and Data Hazards (kernel A-1)

ch10-dep-chain.s is a compact version of course lab3 kernel A-1: an ALU dependency chain where every instruction reads its predecessor's result (a RAW dependency):

```asm
    li   t0, 100
    li   t1, 7
    add  t3, t0, t1     # t3 = 107
    sub  t4, t3, t1     # t4 = 100
    add  t5, t4, t3     # t5 = 207
    add  t6, t5, t1     # t6 = 214
```

Run it in Ripes on each of the four 5-stage pipeline models (switch via the chip icon at top left): `RV32_5S_NO_FW_HZ` (no forwarding, no interlock) prints the **wrong value 7** — hazards are first a correctness issue; adding the interlock makes it correct but bubble-ridden; adding forwarding removes the bubbles, and you can see a forwarding path selected (green dot) in the datapath. The correct 214 only holds with the interlock. The theory of data hazards lives in the pipelining chapter of the computer-architecture notes; here we only practice triggering and observing them with assembly.

## 10.3 load-use: The Hazard Forwarding Cannot Fix

The result of `lw` is only available at the end of the MEM stage, so the very next instruction still leaves **one bubble** even on the fully-equipped `RV32_5S` — this is the load-use hazard: forwarding cannot fix it, and only an interlock stall or compiler scheduling (inserting an independent instruction between lw and its consumer) helps. The course lab's interesting finding: after scheduling, cycles stay the same while IC grows by 1 — it still counts as an optimization because it removes a stall source that no microarchitecture can eliminate, freeing CPI headroom for everything else.

## 10.4 The Unrolling Ledger (kernel A-3 Revisited)

Back to A-3 from Chapter 6: the rolled version runs 3 instructions per iteration with 1 branch; unrolled 4x it runs 9 instructions per iteration with still 1 branch. Do the math with the iron law (the slope method of lab3 task 3.5): each taken branch flushes 2 cycles on RV32_5S. With N iterations — the rolled version has N branches, the unrolled has N/4, so **cycles saved ≈ 2 × (3N/4)**; the price is higher IC (longer code) and fetch pressure. Unrolling is the textbook "trade IC for CPI".

## 10.5 ISA Extensions and Amdahl (kernels A-4 / A-5)

The counter-intuitive experiment of lab4 task 4.2: compute 123×456 with software shift-and-add (RV32I, ~10 loop iterations) versus hardware `mul` (check the M extension). Total cycles drop dramatically, yet **CPI actually rises** — with IC collapsing, the pipeline fill (+4 cycles) and ecall stalls can no longer be amortized. Lesson: judging an optimization by CPI alone misleads; always return to the whole three-term formula.

The Amdahl program of task 4.3 splits code into an "optimizable multiply phase" and a "non-optimizable addition phase", verifying Speedup = 1/((1-f)+f/s): however large the local speedup, overall speedup is capped at 1/(1-f). This is the theoretical basis for profiling before optimizing an LLM kernel.

## 10.6 Access Patterns and Cache: the Stride Experiment

All the optimizations so far make computation faster; once data grows large, the bottleneck shifts to "**fetching** is slow". ch10-cache-stride.s is the finale of these notes (course lab5 style): a 16×16 integer matrix (1 KB), traversed 8 times.

![[stride-cache-locality.png]]

- **stride = 4 bytes** (sequential): every access lands in the cache line just brought in — hit rate near 100%, minimal total cycles.
- **stride = 64 bytes** (change `addi s1, s1, 4` to `addi s1, s1, 64`): every access jumps to the next cache line, and the freshly loaded data is used exactly once before being evicted — spatial locality destroyed, hit rate collapses, and the program visibly slows.

Same code, same IC — only the access order changes, and the performance differs drastically. This is the reason the memory hierarchy exists, and the performance footnote to the array-stride knowledge of Chapter 5. How caches work (blocks, sets, hits/misses) is covered in the memory-hierarchy chapter of the computer-architecture notes.

## 10.7 Summary and Further Reading

- The iron law T = IC × CPI × T_clk is the master ledger; its terms belong to the compiler, microarchitecture and hardware respectively.
- Dependency chains trigger data hazards: interlocks ensure correctness, forwarding ensures performance, and load-use is not fully cured by either.
- Loop unrolling trades IC for CPI; hardware multiply saves IC but may raise CPI; Amdahl's Law caps overall speedup.
- Access patterns determine the cache hit rate; the stride experiment is the most direct demo of same code, different performance.

Further reading: the pipelining-hazards lecture (lec3), performance-measurement lecture (lec4) and memory-hierarchy/cache lecture (lec5) in the computer-architecture notes — the experimental perspective here and the theoretical derivations there complement each other.

## 10.8 Exercises

1. Run ch10-dep-chain.s on all four pipeline models; fill in a table of cycles/IC/CPI/printed value and explain why the no-forwarding version prints exactly 7.
2. Use ch10-cache-stride.s with the Cache tab in Ripes to record hit rate and cycles at stride 4 vs 64, and verify the claims of 10.6.
3. Unroll A-3 to 8 copies; predict and measure the cycles saved with the iron law (hint: 2 cycles per taken branch flush).
4. Thinking question: if the matrix is larger than L1 cache, can stride-4 traversal still keep a high hit rate? What does this imply for loop tiling?
