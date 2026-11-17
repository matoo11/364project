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

Base set (chapter 4): `lw`, `sw`, `add`, `sub`, `and`, `or`, `beq`.
Plan for 32-bit (RV32I): 32 registers × 32 bits, word-addressed memories.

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

## 4. Test programs

- One small program per instruction type, then one program that uses everything
  (e.g. sum an array from memory and store the result).
- Write them in assembly, assemble with RARS or Venus to get the hex machine code,
  and load the hex into instruction memory.
- Each run: screenshot the registers and data memory before and after, and compare
  with what RARS gives for the same program.

## 5. Open questions

- [ ] Which simulator does the course use? (Logisim Evolution, Digital, or Verilog in Vivado/ModelSim)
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
