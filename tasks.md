# Tasks: building the processor

Only the coding part: the VHDL design and its tests. The README, research, report and
slides come after the processor works.

Rules for every task:
- VHDL-93, `ieee.std_logic_1164` + `ieee.numeric_std`, one entity per file in `design/`.
- Every part has a testbench in `tests/` that checks its outputs with `assert`s, so a
  wrong value shows as an error in ModelSim instead of needing to read the waveform.
- Tick a box only when the testbench passes. Commit after each ticked task.

## Phase 0: Setup

- [ ] 0.1 Install ModelSim-Intel Starter 17.1
- [ ] 0.2 Install RARS (to assemble test programs and get the expected results)
- [ ] 0.3 Quartus project `design/riscv_pipeline.qpf`: MAX 10 `10M50DAF484C7G`, VHDL-93
- [ ] 0.4 `tests/run.do`: ModelSim script that compiles `design/*.vhd` plus one testbench and runs it
- [ ] 0.5 `design/riscv_pkg.vhd`: shared constants (opcodes, ALU operation codes) so every file uses the same values

## Phase 1: Components

| # | File | Inputs → outputs | The testbench checks |
|---|---|---|---|
| 1.1 | `mux2.vhd` | `a, b, sel` → `y` (32-bit) | `sel=0` gives `a`, `sel=1` gives `b` |
| 1.2 | `mux3.vhd` | `a, b, c, sel(1:0)` → `y` | each select value (needed for WB: ALU / memory / PC+4 for `jal`) |
| 1.3 | `adder32.vhd` | `a, b` → `sum` | 0+4, PC+4, negative offset, overflow wraps |
| 1.4 | `pc_reg.vhd` | `clk, reset, pc_next` → `pc` | reset gives 0; loads `pc_next` on the rising edge |
| 1.5 | `instr_mem.vhd` | `addr` → `instr` | reads the program word by word (address / 4) |
| 1.6 | `reg_file.vhd` | `clk, we, rs1, rs2, rd, wd` → `rd1, rd2` | write then read back; two reads at once; writes to `x0` ignored |
| 1.7 | `imm_gen.vhd` | `instr` → `imm` | one real instruction of each format I, S, B, U, J, positive and negative |
| 1.8 | `alu.vhd` | `a, b, op` → `result, zero` | add, sub, and, or, slt (signed, both ways); `zero` = 1 only when result = 0 |
| 1.9 | `alu_control.vhd` | `alu_op, funct3, funct7b5` → `op` | `add`/`sub`/`and`/`or`/`slt`, loads/stores use add, branches use sub |
| 1.10 | `control.vhd` | `opcode` → `RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, ALUOp` | the full signal table for R, `lw`, `sw`, `beq` |
| 1.11 | `data_mem.vhd` | `clk, addr, wd, MemRead, MemWrite` → `rd` | store then load; nothing written when `MemWrite=0` |

## Phase 2: Single-cycle processor (the backup)

- [ ] 2.1 `riscv_single.vhd`: connect all Phase 1 parts like the chapter 4 datapath
- [ ] 2.2 `programs/p1_alu.s`: `add`, `sub`, `and`, `or`
- [ ] 2.3 `programs/p2_mem.s`: `sw` then `lw` back
- [ ] 2.4 `programs/p3_branch.s`: `beq` taken and not taken
- [ ] 2.5 Assemble each in RARS; put the machine code in `instr_mem`
- [ ] 2.6 `tests/tb_riscv_single.vhd`: run each program and assert the final registers / memory match RARS
- [ ] 2.7 Git tag `single-cycle-working`

## Phase 3: Pipeline

| # | File | Carries |
|---|---|---|
| 3.1 | `if_id.vhd` | PC, instruction |
| 3.2 | `id_ex.vhd` | PC, `rd1`, `rd2`, immediate, `rd`, funct3, funct7 bit, EX + MEM + WB control |
| 3.3 | `ex_mem.vhd` | branch target, Zero, ALU result, `rd2` (store data), `rd`, MEM + WB control |
| 3.4 | `mem_wb.vhd` | memory data, ALU result, `rd`, WB control |

- [ ] 3.1-3.4 each register: testbench checks it holds its inputs until the next clock edge and clears on reset
- [ ] 3.5 `riscv_pipeline.vhd`: the single-cycle datapath split into 5 stages with the 4 registers between them
- [ ] 3.6 The register write uses `rd` and `RegWrite` from MEM/WB, not from the current instruction
- [ ] 3.7 Programs 1-3 rewritten with `nop`s (3 between dependent instructions, after each branch)
- [ ] 3.8 `tests/tb_riscv_pipeline.vhd`: same checks as 2.6, all programs pass
- [ ] 3.9 Testbench prints which instruction is in each stage every cycle (for the 5-instructions-at-once screenshot)
- [ ] 3.10 Git tag `pipeline-working`

## Phase 4: Bonus instructions

Each one: update `control`, `alu_control` / `alu` / `imm_gen` / `data_mem` as needed,
extend their testbenches, add a test program, rerun **all** earlier tests.

Group 1:
- [ ] 4.1 `addi`: I-type ALU, ALUSrc = immediate
- [ ] 4.2 `lui`: U-type, writes `imm` (upper 20 bits) to `rd`
- [ ] 4.3 `bne`: branch when Zero = 0

Group 2:
- [ ] 4.4 `slt`: ALU sets 1 if `a < b` (signed)
- [ ] 4.5 `lb` / `sb`: byte load (sign-extended) and byte store, using funct3 in `data_mem`
- [ ] 4.6 `jal`: jump to PC + imm, write PC + 4 to `rd` (uses `mux3` in WB)

- [ ] 4.7 `programs/p_final.s`: one program using every instruction (e.g. sum an array, store the result)
- [ ] 4.8 Every testbench passes; git tag `final`

## Phase 5: Check before writing the report

- [ ] 5.1 Quartus Analysis & Synthesis: no errors, no latches inferred
- [ ] 5.2 RTL Viewer screenshot of the top level and each part (for the report)
- [ ] 5.3 Waveform screenshot of every component testbench in `tests/screenshots/`
- [ ] 5.4 Clean up: comments at the top of each file saying what it does and its ports
