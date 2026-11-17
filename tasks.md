# Tasks

Due **8 December 2026**. Tick a box when the task is done **and** tested.
Owner: write a name in the brackets once the team is set.

## Phase 0: Setup (16-17 Nov)

- [x] 0.1 Create the repo, folders and plan (`README.md`, `brainstorm.md`)
- [x] 0.2 Choose the design (pipelined) and tools (VHDL, Quartus 17.1)
- [ ] 0.3 Fill in team names and IDs in `README.md` []
- [ ] 0.4 Install ModelSim-Intel Starter 17.1 []
- [ ] 0.5 Install RARS (assembler) []
- [ ] 0.6 Create the Quartus project `design/riscv_pipeline.qpf` (MAX 10 `10M50DAF484C7G`, VHDL-93) []
- [ ] 0.7 Write a small ModelSim script (`tests/run.do`) that compiles and runs a testbench []

## Phase 1: Components (17-22 Nov)

Each part: write the VHDL in `design/`, write its testbench in `tests/`, run it, save a
waveform screenshot in `tests/screenshots/`.

- [ ] 1.1 `mux2`: 2-to-1, 32-bit []
- [ ] 1.2 `adder32`: 32-bit adder []
- [ ] 1.3 `pc_reg`: PC register with reset []
- [ ] 1.4 `instr_mem`: ROM, word-addressed, loaded with a program []
- [ ] 1.5 `reg_file`: 32 × 32-bit, 2 reads, 1 write, `x0` = 0 []
- [ ] 1.6 `imm_gen`: I, S, B, U, J immediates (sign-extended) []
- [ ] 1.7 `alu`: add, sub, and, or, slt (+ Zero flag) []
- [ ] 1.8 `alu_control`: ALUOp + funct3/funct7 → ALU operation []
- [ ] 1.9 `control`: opcode → RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, ALUOp []
- [ ] 1.10 `data_mem`: RAM, word read/write []

## Phase 2: Single-cycle processor (23-26 Nov)

- [ ] 2.1 Top level `riscv_single.vhd`: connect all parts []
- [ ] 2.2 Test program 1: `add`, `sub`, `and`, `or` []
- [ ] 2.3 Test program 2: `lw`, `sw` []
- [ ] 2.4 Test program 3: `beq` (taken and not taken) []
- [ ] 2.5 Compare final registers and memory with RARS []
- [ ] 2.6 Tag the working version in git (`single-cycle-working`) as a backup []

## Phase 3: Pipeline (27 Nov-1 Dec)

- [ ] 3.1 `if_id` pipeline register []
- [ ] 3.2 `id_ex` pipeline register (data + EX/MEM/WB control) []
- [ ] 3.3 `ex_mem` pipeline register (data + MEM/WB control) []
- [ ] 3.4 `mem_wb` pipeline register (data + WB control) []
- [ ] 3.5 Top level `riscv_pipeline.vhd`: put the registers between the stages []
- [ ] 3.6 Carry the destination register number (`rd`) down to WB []
- [ ] 3.7 Rerun test programs 1-3 with `nop`s added []
- [ ] 3.8 Screenshot showing 5 instructions in 5 stages at once []

## Phase 4: Bonus instructions (1-3 Dec)

Group 1 (+1 mark):
- [ ] 4.1 `lui` (U-type) []
- [ ] 4.2 `addi` (I-type ALU) []
- [ ] 4.3 `bne` []

Group 2 (+1 mark):
- [ ] 4.4 `lb` / `sb` (byte load/store) []
- [ ] 4.5 `slt` []
- [ ] 4.6 `jal` (jump, saves PC + 4 in `rd`) []

- [ ] 4.7 Final program using every instruction (e.g. sum an array) []
- [ ] 4.8 Fill the instructions and test results tables in `README.md` []

## Phase 5: Research, Part 2 (from 23 Nov, done by 4 Dec)

- [ ] 5.1 Choose about 10 variants across all categories (see `brainstorm.md`) []
- [ ] 5.2 Comparison table: pipeline, ISA extensions, area, power, clock, execution model, domain, OS, openness []
- [ ] 5.3 A reference for every number []
- [ ] 5.4 Question 1: pipeline depth vs CPI, clock frequency and hazards []
- [ ] 5.5 Question 2: in-order vs out-of-order []
- [ ] 5.6 Question 3: no cache → L1 → L1 + L2 []
- [ ] 5.7 Question 4: best variants for IoT, real-time, HPC, ML []
- [ ] 5.8 Design trade-offs discussion []

## Phase 6: Report (3-6 Dec)

- [ ] 6.1 Cover page (title, names, IDs, date) []
- [ ] 6.2 Table of contents []
- [ ] 6.3 Objectives []
- [ ] 6.4 Introduction to the processor []
- [ ] 6.5 Specs and design decisions []
- [ ] 6.6 Implementation (datapath diagram, each component) []
- [ ] 6.7 Results: component waveforms + program runs []
- [ ] 6.8 Part 2 research []
- [ ] 6.9 Conclusion []
- [ ] 6.10 Proofread and export PDF []

## Phase 7: Presentation (5-7 Dec)

- [ ] 7.1 Slides with figures and tables (not text only) []
- [ ] 7.2 Split the slides so every member presents []
- [ ] 7.3 Live demo or recorded ModelSim run []
- [ ] 7.4 Prepare Q/A answers (why `nop`s, what each control signal does, how a branch works) []
- [ ] 7.5 Rehearse []

## Phase 8: Submit (8 Dec)

- [ ] 8.1 Final check against the brief and rubric []
- [ ] 8.2 Zip the design, tests, programs, report and slides []
- [ ] 8.3 Submit on Blackboard []
