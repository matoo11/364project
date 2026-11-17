# Brainstorm

## 1. Which processor?

| Option | Max mark | Bonus | Best total |
|---|---|---|---|
| Single-cycle | 16/20 | +1 per 3 new instructions, up to 12 → +4 | 20 with 12 extra instructions |
| **Pipelined, no hazard handling** | **20/20** | +1 per 3 new instructions, up to 6 → +2 | **20 + 2 bonus** |

**Idea:** build the single-cycle processor first, test it, then add the four pipeline
registers (IF/ID, ID/EX, EX/MEM, MEM/WB) to turn it into the 5-stage pipeline.
Most of the work (ALU, register file, control, memories) is shared, and if time runs out
we still have a working single-cycle design to submit.

"No hazard handling" means the hardware has no forwarding or stalling: the test programs
put `nop`s between dependent instructions (and after branches) instead.

## 2. Instructions

Base set (chapter 4): `ld`, `sd`, `add`, `sub`, `and`, `or`, `beq`.
64-bit (RV64I) like the chapter 4 slides: 64-bit PC, 32 registers × 64 bits, byte-addressed memories.

Bonus instructions come in groups of 3: one data movement, one ALU, one branch.

| Group | Data movement | ALU | Branch |
|---|---|---|---|
| 1 | `lui` | `addi` | `bne` |
| 2 | `lb` / `sb` | `slt` | `jal` |
| 3 | `lh` / `sh` | `xor` | `blt` |
| 4 | `auipc` | `sll` | `jalr` |

Pipelined needs only groups 1-2 (6 instructions). Single-cycle can use all 4 (12).

## 3. Components to build and test one by one

1. PC register + PC+4 adder
2. Instruction memory (ROM loaded with the test program)
3. Register file (2 read ports, 1 write port, x0 always 0)
4. Immediate generator (I, S, B, U, J formats)
5. ALU + ALU control (funct3 / funct7 → operation)
6. Main control unit (opcode → RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, ALUOp)
7. Data memory (RAM)
8. Branch target adder + PC mux
9. (Pipelined) the four pipeline registers, carrying the control signals forward

## 3b. VHDL plan

Same setup as the ITCE211 labs: Quartus Prime Lite 17.1, MAX 10 `10M50DAF484C7G` (DE10-Lite),
ModelSim for simulation. Every part is its own entity in `design/`, wired together with
components in the top level (the same style as the lab `counter.vhd`).

Conventions: `std_logic` / `std_logic_vector` with `ieee.numeric_std`, VHDL-93 (safest in
Quartus 17.1), 64-bit data, rising-edge clock, synchronous active-high reset.

| File | Entity | Job |
|---|---|---|
| `pc_reg.vhd` | `pc_reg` | Holds the PC; loads the next PC on each clock |
| `adder64.vhd` | `adder64` | PC + 4 and the branch target |
| `mux2.vhd` | `mux2` | 2-to-1, 64-bit (ALUSrc, MemtoReg, PCSrc) |
| `instr_mem.vhd` | `instr_mem` | ROM holding the test program |
| `reg_file.vhd` | `reg_file` | 32 × 64-bit, 2 reads, 1 write, x0 = 0 |
| `imm_gen.vhd` | `imm_gen` | Builds the I / S / B / U / J immediates |
| `control.vhd` | `control` | Opcode → control signals |
| `alu_control.vhd` | `alu_control` | ALUOp + funct3/funct7 → ALU operation |
| `alu.vhd` | `alu` | add, sub, and, or, xor, slt, shifts; Zero flag |
| `data_mem.vhd` | `data_mem` | RAM for loads and stores |
| `if_id.vhd`, `id_ex.vhd`, `ex_mem.vhd`, `mem_wb.vhd` | pipeline registers | Carry data + control between stages |
| `riscv_pipeline.vhd` | `riscv_pipeline` | Top level: connects everything |

Testing: one testbench per part in `tests/` (`tb_alu.vhd`, `tb_reg_file.vhd`, ...) run in
ModelSim, plus `tb_riscv_pipeline.vhd` that runs a whole program and checks the registers.
Waveform screenshots go in the report's Results section.

Like the textbook, the register file writes in the first half of the cycle (falling edge)
and reads in the second half, so an instruction in ID can read a value WB writes in the
same cycle: dependent instructions need 2 `nop`s between them in the test programs.
The branch is decided in MEM, so 3 `nop`s go after each branch.

## 4. Test programs

- One small program per instruction type, then one program that uses everything
  (e.g. sum an array from memory and store the result).
- Write them in assembly, assemble with RARS or Venus to get the hex machine code,
  and load the hex into instruction memory.
- Each run: screenshot the registers and data memory before and after, and compare
  with what RARS gives for the same program.

## 5. Open questions

- [x] Tools: **VHDL in Quartus Prime Lite 17.1**, simulated in **ModelSim-Intel Starter** (decided 16 Nov)
- [ ] Group members (up to 3): names and IDs for the cover page
- [x] Final choice: **pipelined** (decided 16 Nov: base 20/20 + up to 2 bonus)
- [x] Bonus instructions: group 1 (`lui`, `addi`, `bne`) and group 2 (`lb`/`sb`, `slt`, `jal`)

## 6. Part 2 research

Pick about 10 variants that cover the whole range, so the comparison has a clear story:

| Category | Variants |
|---|---|
| Tiny / bit-serial | SERV, FemtoRV |
| Small embedded (IoT, MCU) | PicoRV32, Ibex, CV32E40P, ESP32-C3 |
| Application / Linux | Rocket, CVA6 (Ariane), T-Head C906 |
| Out-of-order high performance | BOOM v3, XiangShan (Kunminghu), SiFive P870 |
| Vector / ML / GPU-like | Ara, SiFive X280, Vortex, Kendryte K210 |

Compare: pipeline stages, ISA extensions, area (LUTs or mm²), power, max clock,
execution model, target domain, OS support, openness. Then answer the 4 questions:
pipeline depth vs CPI and clock, in-order vs out-of-order, cache levels, best fit per domain.
Keep a reference for every number.

## 7. Timeline (today is 16 Nov, due 8 Dec)

| Week | Goal |
|---|---|
| 16-22 Nov | Choose the simulator; build and test every component |
| 23-29 Nov | Full single-cycle processor running test programs; start research |
| 30 Nov-4 Dec | Pipeline registers + bonus instructions; finish research table |
| 5-8 Dec | Report, slides, rehearse the presentation and Q/A |
