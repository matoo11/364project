# Tasks: building the processor

Only the coding part: the VHDL design and its tests. The README, research, report and
slides come after the processor works.

**One task = one commit.** Do the task, check it, commit with the message in the table,
then tick the box.

Rules:
- VHDL-93, `ieee.std_logic_1164` + `ieee.numeric_std`, one entity per file in `design/`.
- Testbenches go in `tests/` and check results with `assert`, so a wrong value shows as an
  error in ModelSim.
- A part is only done when its testbench passes.

## Project structure

What the repo looks like when every task is done:

```
364project/
â”œâ”€â”€ README.md                  # written after the coding is finished
â”œâ”€â”€ brainstorm.md              # the plan
â”œâ”€â”€ tasks.md                   # this file
â”œâ”€â”€ .gitignore
â”‚
â”œâ”€â”€ design/                    # VHDL source + Quartus project
â”‚   â”œâ”€â”€ riscv_pipeline.qpf     # Quartus project
â”‚   â”œâ”€â”€ riscv_pipeline.qsf     # Quartus settings (chip, files, top level)
â”‚   â”œâ”€â”€ riscv_pkg.vhd          # shared constants: opcodes, ALU operation codes
â”‚   â”‚
â”‚   â”œâ”€â”€ mux2.vhd               # 2-to-1 mux, 64-bit
â”‚   â”œâ”€â”€ mux3.vhd               # 3-to-1 mux, 64-bit
â”‚   â”œâ”€â”€ adder64.vhd            # 64-bit adder
â”‚   â”œâ”€â”€ pc_reg.vhd             # program counter
â”‚   â”œâ”€â”€ instr_mem.vhd          # instruction memory (ROM)
â”‚   â”œâ”€â”€ data_mem.vhd           # data memory (RAM)
â”‚   â”œâ”€â”€ reg_file.vhd           # 32 x 64-bit register file
â”‚   â”œâ”€â”€ imm_gen.vhd            # immediate generator
â”‚   â”œâ”€â”€ alu.vhd                # ALU
â”‚   â”œâ”€â”€ alu_control.vhd        # ALU control
â”‚   â”œâ”€â”€ control.vhd            # main control unit
â”‚   â”‚
â”‚   â”œâ”€â”€ if_id.vhd              # pipeline register IF/ID
â”‚   â”œâ”€â”€ id_ex.vhd              # pipeline register ID/EX
â”‚   â”œâ”€â”€ ex_mem.vhd             # pipeline register EX/MEM
â”‚   â”œâ”€â”€ mem_wb.vhd             # pipeline register MEM/WB
â”‚   â”‚
â”‚   â”œâ”€â”€ riscv_single.vhd       # top level: single-cycle (backup)
â”‚   â””â”€â”€ riscv_pipeline.vhd     # top level: 5-stage pipeline (final)
â”‚
â”œâ”€â”€ tests/                     # ModelSim testbenches
â”‚   â”œâ”€â”€ run.do                 # compiles the design + one testbench and runs it
â”‚   â”œâ”€â”€ tb_mux2.vhd
â”‚   â”œâ”€â”€ tb_mux3.vhd
â”‚   â”œâ”€â”€ tb_adder64.vhd
â”‚   â”œâ”€â”€ tb_pc_reg.vhd
â”‚   â”œâ”€â”€ tb_instr_mem.vhd
â”‚   â”œâ”€â”€ tb_data_mem.vhd
â”‚   â”œâ”€â”€ tb_reg_file.vhd
â”‚   â”œâ”€â”€ tb_imm_gen.vhd
â”‚   â”œâ”€â”€ tb_alu.vhd
â”‚   â”œâ”€â”€ tb_alu_control.vhd
â”‚   â”œâ”€â”€ tb_control.vhd
â”‚   â”œâ”€â”€ tb_if_id.vhd
â”‚   â”œâ”€â”€ tb_id_ex.vhd
â”‚   â”œâ”€â”€ tb_ex_mem.vhd
â”‚   â”œâ”€â”€ tb_mem_wb.vhd
â”‚   â”œâ”€â”€ tb_riscv_single.vhd    # runs whole programs on the single-cycle CPU
â”‚   â”œâ”€â”€ tb_riscv_pipeline.vhd  # runs whole programs on the pipeline
â”‚   â””â”€â”€ screenshots/           # waveforms and RTL Viewer images
â”‚
â”œâ”€â”€ programs/                  # test programs (RARS assembly + machine code)
â”‚   â”œâ”€â”€ p1_alu.s               # add, sub, and, or
â”‚   â”œâ”€â”€ p2_mem.s               # ld, sd
â”‚   â”œâ”€â”€ p3_branch.s            # beq
â”‚   â”œâ”€â”€ p1_alu_pipe.s          # the same programs with nops for the pipeline
â”‚   â”œâ”€â”€ p2_mem_pipe.s
â”‚   â”œâ”€â”€ p3_branch_pipe.s
â”‚   â”œâ”€â”€ p_addi.s, p_lui.s, p_bne.s, p_slt.s, p_lb_sb.s, p_jal.s   # bonus tests
â”‚   â”œâ”€â”€ p_final.s              # every instruction together
â”‚   â””â”€â”€ *.hex                  # machine code exported from RARS for each program
â”‚
â”œâ”€â”€ research/                  # Part 2 (later)
â”œâ”€â”€ report/                    # report (later)
â””â”€â”€ slides/                    # presentation (later)
```

How the parts connect (the pipeline, left to right):

```
 IF                 ID                    EX                    MEM              WB
pc_reg â”€â”€> instr_mem â”€â”¬â”€> control          alu_control            data_mem         mux3 â”€â”€> reg_file
   ^      adder64(+4) â”œâ”€> reg_file â”€â”€â”     mux2 (ALUSrc) â”€â”€> alu     â”‚               (write rd)
   â”‚                  â””â”€> imm_gen â”€â”€â”€â”˜     adder64 (branch target)  â”‚
   â””â”€â”€â”€â”€â”€â”€â”€â”€ mux2 (PCSrc) <â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
       |IF/ID|              |ID/EX|                |EX/MEM|              |MEM/WB|
```

## Phase 0: Setup

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 0.1 | Install ModelSim-Intel Starter 17.1 (no commit: software only) | â€“ |
| [â€“] | 0.2 | Install RARS (skipped: the hand-assembled programs are checked by the ModelSim tests instead) | â€“ |
| [x] | 0.3 | Create the Quartus project `design/riscv_pipeline.qpf` / `.qsf` (MAX 10 `10M50DAF484C7G`, VHDL-93) | `Create the Quartus project` |
| [x] | 0.4 | Add Quartus output folders (`db/`, `incremental_db/`, `output_files/`, `simulation/`, `work/`) to `.gitignore` | `Ignore Quartus and ModelSim output` |
| [x] | 0.5 | `tests/run.do`: compile `design/*.vhd` + one testbench and run it | `Add the ModelSim run script` |
| [x] | 0.6 | `design/riscv_pkg.vhd`: opcode constants | `Add opcode constants` |
| [x] | 0.7 | `riscv_pkg.vhd`: ALU operation codes | `Add ALU operation codes` |

## Phase 1: Components

### Simple parts

All Phase 1 testbenches pass in ModelSim-Intel Starter 17.1 (27 Nov).

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 1.1 | `mux2.vhd`: 2-to-1, 64-bit | `Add the 2-to-1 mux` |
| [x] | 1.2 | `tb_mux2.vhd`: `sel=0` â†’ `a`, `sel=1` â†’ `b` | `Test the 2-to-1 mux` |
| [x] | 1.3 | `mux3.vhd`: 3-to-1, 64-bit (WB: ALU / memory / PC+4) | `Add the 3-to-1 mux` |
| [x] | 1.4 | `tb_mux3.vhd`: each select value | `Test the 3-to-1 mux` |
| [x] | 1.5 | `adder64.vhd`: 64-bit adder | `Add the 64-bit adder` |
| [x] | 1.6 | `tb_adder64.vhd`: 0+4, PC+4, negative offset, wrap-around | `Test the 64-bit adder` |
| [x] | 1.7 | `pc_reg.vhd`: PC register, synchronous reset to 0 | `Add the PC register` |
| [x] | 1.8 | `tb_pc_reg.vhd`: reset, loads on rising edge, holds between edges | `Test the PC register` |

### Memories

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 1.9 | `instr_mem.vhd`: ROM, 64 words, word address = `addr / 4` | `Add the instruction memory` |
| [x] | 1.10 | `tb_instr_mem.vhd`: reads words 0, 1, 2 at addresses 0, 4, 8 | `Test the instruction memory` |
| [x] | 1.11 | `data_mem.vhd`: RAM, 64 doublewords (8 bytes each), `ld` / `sd` | `Add the data memory` |
| [x] | 1.12 | `tb_data_mem.vhd`: store then load; no write when `MemWrite=0` | `Test the data memory` |

### Register file

The register file writes on the falling edge (first half of the cycle), like the textbook, so 1.14 also checks a value written and read in the same cycle.

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 1.13 | `reg_file.vhd`: 32 Ã— 64-bit, 2 read ports, 1 write port, `x0` = 0 | `Add the register file` |
| [x] | 1.14 | `tb_reg_file.vhd`: write then read back; two reads at once; writes to `x0` ignored | `Test the register file` |

### Immediate generator

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 1.15 | `imm_gen.vhd`: I-type and S-type | `Add the immediate generator for I and S types` |
| [x] | 1.16 | `tb_imm_gen.vhd`: `ld` and `sd` immediates, positive and negative | `Test I and S immediates` |
| [x] | 1.17 | `imm_gen.vhd`: add B-type | `Add B-type immediates` |
| [x] | 1.18 | `tb_imm_gen.vhd`: `beq` forward and backward | `Test B-type immediates` |

### ALU

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 1.19 | `alu.vhd`: add, sub, and, or + Zero flag | `Add the ALU` |
| [x] | 1.20 | `tb_alu.vhd`: each operation, Zero = 1 only when result = 0 | `Test the ALU` |
| [x] | 1.21 | `alu_control.vhd`: ALUOp + funct3 + funct7 bit â†’ ALU operation | `Add the ALU control` |
| [x] | 1.22 | `tb_alu_control.vhd`: loads/stores â†’ add, branch â†’ sub, R-type â†’ by funct | `Test the ALU control` |

### Control unit

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 1.23 | `control.vhd`: R-type, `ld`, `sd`, `beq` | `Add the control unit` |
| [x] | 1.24 | `tb_control.vhd`: the full signal table for those 4 opcodes | `Test the control unit` |

## Phase 2: Single-cycle processor (the backup)

The test programs were assembled by hand (checked with a small script, not with RARS). `tb_riscv_single` passes in ModelSim (27 Nov): 17 register checks over p1-p3, 0 errors.

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 2.1 | `riscv_single.vhd`: IF part (PC, PC+4 adder, instruction memory) | `Single-cycle: connect the fetch stage` |
| [x] | 2.2 | Add decode: control, register file, immediate generator | `Single-cycle: connect decode` |
| [x] | 2.3 | Add execute: ALU control, ALUSrc mux, ALU, branch adder, PC mux | `Single-cycle: connect execute and branching` |
| [x] | 2.4 | Add memory and write-back: data memory, MemtoReg mux | `Single-cycle: connect memory and write-back` |
| [x] | 2.5 | `programs/p1_alu.s` + its machine code from RARS | `Add the ALU test program` |
| [x] | 2.6 | `tb_riscv_single.vhd`: run p1, assert final registers | `Test the single-cycle processor with ALU instructions` |
| [x] | 2.7 | `programs/p2_mem.s` + machine code | `Add the load/store test program` |
| [x] | 2.8 | `tb_riscv_single.vhd`: run p2, assert registers and memory | `Test the single-cycle processor with loads and stores` |
| [x] | 2.9 | `programs/p3_branch.s` + machine code (taken and not taken) | `Add the branch test program` |
| [x] | 2.10 | `tb_riscv_single.vhd`: run p3, assert registers | `Test the single-cycle processor with branches` |
| [x] | 2.11 | Git tag `single-cycle-working` (no commit: tag only) | â€“ |

## Phase 3: Pipeline

All of Phase 3 passes Quartus synthesis and ModelSim (27 Nov): every pipeline register testbench passes, and `tb_riscv_pipeline` runs all the pipeline programs with 0 errors.

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 3.1 | `if_id.vhd`: PC, instruction | `Add the IF/ID pipeline register` |
| [x] | 3.2 | `tb_if_id.vhd`: holds until the clock edge, clears on reset | `Test the IF/ID register` |
| [x] | 3.3 | `id_ex.vhd`: PC, `rd1`, `rd2`, imm, `rd`, funct bits, EX/MEM/WB control | `Add the ID/EX pipeline register` |
| [x] | 3.4 | `tb_id_ex.vhd` | `Test the ID/EX register` |
| [x] | 3.5 | `ex_mem.vhd`: branch target, Zero, ALU result, store data, `rd`, MEM/WB control | `Add the EX/MEM pipeline register` |
| [x] | 3.6 | `tb_ex_mem.vhd` | `Test the EX/MEM register` |
| [x] | 3.7 | `mem_wb.vhd`: memory data, ALU result, `rd`, WB control | `Add the MEM/WB pipeline register` |
| [x] | 3.8 | `tb_mem_wb.vhd` | `Test the MEM/WB register` |
| [x] | 3.9 | `riscv_pipeline.vhd`: IF stage + IF/ID | `Pipeline: fetch stage` |
| [x] | 3.10 | Add ID stage + ID/EX | `Pipeline: decode stage` |
| [x] | 3.11 | Add EX stage + EX/MEM | `Pipeline: execute stage` |
| [x] | 3.12 | Add MEM stage + MEM/WB | `Pipeline: memory stage` |
| [x] | 3.13 | Add WB: register write uses `rd` and `RegWrite` from MEM/WB | `Pipeline: write-back stage` |
| [x] | 3.14 | Branch decided in MEM: PC mux uses EX/MEM branch target and Zero | `Pipeline: take branches from the EX/MEM register` |
| [x] | 3.15 | Rewrite p1-p3 with `nop`s (`programs/*_pipe.s`) + machine code | `Add nops to the test programs for the pipeline` |
| [x] | 3.16 | `tb_riscv_pipeline.vhd`: run p1, assert registers | `Test the pipeline with ALU instructions` |
| [x] | 3.17 | Run p2 | `Test the pipeline with loads and stores` |
| [x] | 3.18 | Run p3 | `Test the pipeline with branches` |
| [x] | 3.19 | Testbench prints the instruction in each stage every cycle | `Show each pipeline stage in the testbench output` |
| [x] | 3.20 | Git tag `pipeline-working` (no commit: tag only) | â€“ |

## Phase 4: Bonus instructions

All 6 bonus instructions pass in ModelSim (27 Nov): `tb_riscv_pipeline` checks 61 registers over programs 4-13 (including `p_final`) with 0 errors.

Each instruction: change the hardware, extend the part's testbench, add a test program,
rerun every earlier test before committing.

### Group 1 (+1 mark)

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 4.1 | `addi`: control signals for opcode `0010011` | `Add addi to the control unit` |
| [x] | 4.2 | `addi`: ALU control for I-type ALU | `Add addi to the ALU control` |
| [x] | 4.3 | `addi`: test program + pipeline test | `Test addi` |
| [x] | 4.4 | `lui`: U-type in `imm_gen` + test | `Add U-type immediates` |
| [x] | 4.5 | `lui`: control (write `imm` to `rd`) | `Add lui to the control unit` |
| [x] | 4.6 | `lui`: test program + pipeline test | `Test lui` |
| [x] | 4.7 | `bne`: branch when Zero = 0 (funct3 `001`) | `Add bne` |
| [x] | 4.8 | `bne`: test program + pipeline test | `Test bne` |

### Group 2 (+1 mark)

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 4.9 | `slt`: ALU operation + test | `Add slt to the ALU` |
| [x] | 4.10 | `slt`: ALU control (funct3 `010`) | `Add slt to the ALU control` |
| [x] | 4.11 | `slt`: test program + pipeline test | `Test slt` |
| [x] | 4.12 | `lb`: byte read, sign-extended, in `data_mem` + test | `Add byte loads to the data memory` |
| [x] | 4.13 | `sb`: byte write in `data_mem` + test | `Add byte stores to the data memory` |
| [x] | 4.14 | `lb` / `sb`: pass funct3 to memory through the pipeline | `Carry funct3 to the memory stage` |
| [x] | 4.15 | `lb` / `sb`: test program + pipeline test | `Test lb and sb` |
| [x] | 4.16 | `jal`: J-type in `imm_gen` + test | `Add J-type immediates` |
| [x] | 4.17 | `jal`: control, jump to PC + imm | `Add jal to the control unit` |
| [x] | 4.18 | `jal`: write PC + 4 to `rd` with `mux3` in WB | `Write the return address for jal` |
| [x] | 4.19 | `jal`: test program + pipeline test | `Test jal` |

### Final program

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 4.20 | `programs/p_final.s`: every instruction (e.g. sum an array, store the result) | `Add the final test program` |
| [x] | 4.21 | Pipeline test for `p_final` | `Test the final program` |
| [x] | 4.22 | Git tag `final` (no commit: tag only) | â€“ |

## Phase 5: Clean-up

The Quartus project (riscv_pipeline.qpf, loaded with p_final) synthesizes with 0 errors and no latches: 14,125 logic elements (28% of the MAX 10), 0 memory bits. The register file is kept out of block RAM (AUTO_RAM_RECOGNITION OFF) so "write first half, read second half" also holds on the chip.

| âœ“ | # | Task | Commit message |
|---|---|---|---|
| [x] | 5.1 | Fix every Quartus synthesis warning about latches | `Remove inferred latches` |
| [x] | 5.2 | Header comment in each design file (what it does, ports) | `Document every design file` |
| [x] | 5.3 | Header comment in each testbench (what it checks) | `Document every testbench` |
| [x] | 5.4 | RTL Viewer and waveform screenshots in `tests/screenshots/` | `Add the RTL and waveform screenshots` |

## Phase 6: Finishing the project

The fixes found by the deep tests first, then the writing.

| ✓ | # | Task | Commit message |
|---|---|---|---|
| [x] | 6.1 | Stop loop (`done: beq x0, x0, done`) at the end of every test program, so the PC never runs past the program | `Stop every test program with a loop` |
| [x] | 6.2 | Start every design output at 0, so the simulation has no undefined values before the first clock | `Start the outputs at 0` |
| [x] | 6.3 | Remove the last warnings from `tb_instr_mem` and `run.do` | `Remove the last simulation warnings` |
| [x] | 6.4 | Group member names in the README | `Add the group members` |
| [ ] | 6.5 | README: test results, how to run it, no more RARS | `Finish the README` |
| [x] | 6.6 | Datapath diagram (`report/datapath.png`) | `Add the datapath diagram` |
| [x] | 6.7 | Part 2: research comparing the RISC-V variants | `Add the RISC-V variants research` |
| [x] | 6.8 | Report | `Add the report` |
| [x] | 6.9 | Slides | `Add the slides` |
| [x] | 6.10 | Report: longer research part (about 14,000 words in total) | `Expand the research` |
| [x] | 6.11 | Research questions: more real data, tables and sources | `Add more data to the research questions` |
| [x] | 6.12 | Report design like the BENAA report (Times New Roman, chapters, abstract, lists of tables and figures) | `Change the report design` |
| [x] | 6.13 | Keep the old report layout, only the BENAA look (font, colours, tables, captions) | `Keep the old report layout` |
| [x] | 6.14 | Mark the research requirements in red in the table of contents | `Mark the research parts in the contents` |
| [x] | 6.15 | Report: section 5.5, the test programs checked on the Ripes simulator (78/78 match) | `Add the Ripes check to the report` |
