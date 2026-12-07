# 5-Stage Pipelined RISC-V Processor (RV32I subset)

ITCE 364 Computer Architecture I project, University of Bahrain, Semester I 2026-2027.
A 5-stage pipelined RISC-V processor written in VHDL, built in Quartus Prime Lite and
simulated in ModelSim, plus a research comparison of real RISC-V processors.

**Due:** 8 December 2026 (Blackboard)

## Team

I did this project alone.

| Name | ID | Role |
|---|---|---|
| Ali Hussain Abdulwahab | 202203656 | Everything: design, VHDL, testing, research, report and slides |

## Status

- [x] Plan and tools chosen ([brainstorm.md](brainstorm.md)); full task list in [tasks.md](tasks.md)
- [ ] Components written and tested one by one
- [ ] Single-cycle processor running a program
- [ ] Pipeline registers added (5 stages)
- [ ] Bonus instructions
- [ ] Part 2 research
- [ ] Report and slides

## Processor specs

| | |
|---|---|
| ISA | RISC-V RV32I subset, 32-bit |
| Pipeline | 5 stages: IF → ID → EX → MEM → WB |
| Hazard handling | None (as the brief allows): the programs use `nop`s |
| Registers | 32 × 32-bit, `x0` always 0 |
| Memories | Separate instruction memory (ROM) and data memory (RAM) |
| Clock | Single clock, rising edge; synchronous reset |
| Target chip | Intel MAX 10 `10M50DAF484C7G` (DE10-Lite) |

## Supported instructions

| Instruction | Type | Kind | Opcode | funct3 | funct7 | Status |
|---|---|---|---|---|---|---|
| `add`  | R | ALU | 0110011 | 000 | 0000000 | Base |
| `sub`  | R | ALU | 0110011 | 000 | 0100000 | Base |
| `and`  | R | ALU | 0110011 | 111 | 0000000 | Base |
| `or`   | R | ALU | 0110011 | 110 | 0000000 | Base |
| `lw`   | I | Data movement | 0000011 | 010 | – | Base |
| `sw`   | S | Data movement | 0100011 | 010 | – | Base |
| `beq`  | B | Branch | 1100011 | 000 | – | Base |
| `lui`  | U | Data movement | 0110111 | – | – | Bonus 1 |
| `addi` | I | ALU | 0010011 | 000 | – | Bonus 1 |
| `bne`  | B | Branch | 1100011 | 001 | – | Bonus 1 |
| `lb` / `sb` | I / S | Data movement | 0000011 / 0100011 | 000 | – | Bonus 2 |
| `slt`  | R | ALU | 0110011 | 010 | 0000000 | Bonus 2 |
| `jal`  | J | Branch (jump) | 1101111 | – | – | Bonus 2 |

## Architecture

TODO: datapath diagram (`report/datapath.png`) once the top level is done.

| Stage | What happens | Parts used |
|---|---|---|
| IF | Fetch the instruction at PC; PC ← PC + 4 (or branch target) | `pc_reg`, `instr_mem`, `adder32` |
| ID | Decode; read two registers; build the immediate; set control signals | `reg_file`, `imm_gen`, `control` |
| EX | ALU operation; work out the branch target and whether to branch | `alu`, `alu_control`, `adder32`, `mux2` |
| MEM | Load from or store to data memory | `data_mem` |
| WB | Write the result back to the register file | `mux2`, `reg_file` |

Pipeline registers `if_id`, `id_ex`, `ex_mem` and `mem_wb` sit between the stages and carry
both the data and the control signals the later stages need.

### Why the programs need `nop`s

There is no forwarding or stalling. A register is written at the end of WB, so an
instruction that reads it must be at least 3 instructions later. Branches are decided in
EX, so the instructions right after a branch also need `nop`s.

```asm
addi x1, x0, 5
nop
nop
nop
add  x2, x1, x1   # now reads x1 = 5
```

## Repository layout

| Path | Contents |
|---|---|
| `design/` | VHDL source, one entity per file, and the Quartus project (`riscv_pipeline.qpf`) |
| `tests/` | ModelSim testbenches (`tb_alu.vhd`, ..., `tb_riscv_pipeline.vhd`) and waveform screenshots |
| `programs/` | Test programs: assembly (`.s`) and the machine code loaded into `instr_mem` |
| `research/` | Part 2 comparison table, notes and references |
| `report/` | Final report and figures |
| `slides/` | Presentation |

## Tools

- Quartus Prime Lite 17.1 (VHDL-93)
- ModelSim-Intel FPGA Starter Edition 17.1
- RARS, to assemble the test programs and check the expected results

## How to build and simulate

TODO once the design exists:
1. Open `design/riscv_pipeline.qpf` in Quartus and run Analysis & Synthesis.
2. Run a testbench in ModelSim (exact commands go here).
3. To change the program: assemble it in RARS, export the machine code, and paste it into `instr_mem.vhd`.

## Tests and results

| Test | What it checks | Result |
|---|---|---|
| `tb_alu` | Every ALU operation and the Zero flag | TODO |
| `tb_reg_file` | Reads, writes, `x0` stays 0 | TODO |
| `tb_imm_gen` | I / S / B / U / J immediates | TODO |
| `tb_control` | Control signals for each opcode | TODO |
| `tb_riscv_pipeline` | Full programs: final register and memory values match RARS | TODO |

## Part 2: Research

Comparison of RISC-V variants (pipeline depth, ISA extensions, area, power, clock,
execution model, target domain, OS support, openness), followed by answers to the four
questions in the brief. See `research/`.

## References

- D. A. Patterson and J. L. Hennessy, *Computer Organization and Design RISC-V Edition*, chapter 4
- *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*
- TODO: research sources
