# 5-Stage Pipelined RISC-V Processor (RV64I subset)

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
- [x] Components written and tested one by one (15 components, 15 testbenches)
- [x] Single-cycle processor running programs (`riscv_single.vhd`)
- [x] Pipeline registers added (5 stages, `riscv_pipeline.vhd`)
- [x] Bonus instructions (groups 1 and 2)
- [x] Part 2 research
- [x] Report and slides

## Processor specs

| | |
|---|---|
| ISA | RISC-V RV64I subset, 64-bit registers and addresses, 32-bit instructions |
| Pipeline | 5 stages: IF → ID → EX → MEM → WB |
| Hazard handling | None (as the brief allows): the programs use `nop`s |
| Branches | Decided in MEM, so 3 `nop`s after every branch or jump |
| Registers | 32 × 64-bit, `x0` always 0; written on the falling edge, so WB and ID can use the same register in one cycle |
| Memories | Separate instruction memory (ROM) and data memory (RAM, 64 × 64-bit = 512 bytes) |
| Clock | Single clock, rising edge; reset |
| Target chip | Intel MAX 10 `10M50DAF484C7G` (DE10-Lite) |
| Synthesis | 0 errors, 10,639 of 49,760 logic elements (21%), 6,936 registers, Fmax 94.65 MHz |

## Supported instructions

| Instruction | Type | Kind | Opcode | funct3 | funct7 | Status |
|---|---|---|---|---|---|---|
| `add`  | R | ALU | 0110011 | 000 | 0000000 | Base |
| `sub`  | R | ALU | 0110011 | 000 | 0100000 | Base |
| `and`  | R | ALU | 0110011 | 111 | 0000000 | Base |
| `or`   | R | ALU | 0110011 | 110 | 0000000 | Base |
| `ld`   | I | Data movement | 0000011 | 011 | – | Base |
| `sd`   | S | Data movement | 0100011 | 011 | – | Base |
| `beq`  | B | Branch | 1100011 | 000 | – | Base |
| `lui`  | U | Data movement | 0110111 | – | – | Bonus 1 |
| `addi` | I | ALU | 0010011 | 000 | – | Bonus 1 |
| `bne`  | B | Branch | 1100011 | 001 | – | Bonus 1 |
| `lb` / `sb` | I / S | Data movement | 0000011 / 0100011 | 000 | – | Bonus 2 |
| `slt`  | R | ALU | 0110011 | 010 | 0000000 | Bonus 2 |
| `jal`  | J | Branch (jump) | 1101111 | – | – | Bonus 2 |

## Architecture

![Datapath](report/datapath.png)

| Stage | What happens | Parts used |
|---|---|---|
| IF | Fetch the instruction at PC; PC ← PC + 4 (or the branch target) | `pc_reg`, `instr_mem`, `adder64`, `mux2` |
| ID | Decode; read two registers; build the immediate; set the control signals | `reg_file`, `imm_gen`, `control` |
| EX | ALU operation; work out the branch target and whether the condition is true | `alu`, `alu_control`, `adder64`, `mux2` |
| MEM | Load from or store to data memory; take the branch if needed | `data_mem` |
| WB | Write the result back to the register file | `mux3`, `reg_file` |

Pipeline registers `if_id`, `id_ex`, `ex_mem` and `mem_wb` sit between the stages and carry
both the data and the control signals the later stages need.

### Why the programs need `nop`s

There is no forwarding or stalling. A register is written in WB on the falling edge, so an
instruction that reads it must be at least 3 instructions later (2 `nop`s in between).
Branches and `jal` are decided in MEM, so the 3 instructions right after them would already
be in the pipeline: they are `nop`s.

```asm
addi x1, x0, 5
nop
nop
add  x2, x1, x1   # now reads x1 = 5
```

## Repository layout

| Path | Contents |
|---|---|
| `design/` | VHDL source, one entity per file, and the Quartus project (`riscv_pipeline.qpf`) |
| `design/programs_pkg.vhd` | Machine code of all test programs; the generic `PROG` picks which one runs |
| `tests/` | ModelSim testbenches, the `run.do` script, and waveform screenshots in `tests/screenshots/` |
| `programs/` | Test programs: assembly (`.s`, with the expected results at the top) and machine code (`.hex`) |
| `research/` | Chart used in the Part 2 research |
| `report/` | Final report (`report.pdf`, `report.docx`), slides (`slides.pptx`) and the datapath figure |

## Tools

- Quartus Prime Lite 17.1 (VHDL-93)
- ModelSim-Intel FPGA Starter Edition 17.1
- Python, to check the hand-assembled machine code and the expected results
- [Ripes](https://github.com/mortbopet/Ripes), to run the same programs on a second simulator and compare

## How to build and simulate

1. **Synthesis:** open `design/riscv_pipeline.qpf` in Quartus and run Compile Design
   (or Analysis & Synthesis only).
2. **Simulation:** in ModelSim, go to File > Change Directory and pick the project folder, then type:

   ```
   do tests/run.do tb_riscv_pipeline
   ```

   Put any testbench name instead of `tb_riscv_pipeline` (for example `tb_alu` or
   `tb_riscv_single`). The script compiles the packages and all design files, runs the
   testbench, and shows the waveform. A wrong value prints an error in the transcript.
3. **Running another program:** the machine code of each program is in `design/programs_pkg.vhd`
   (numbers 1–13, listed at the top of the file). Change the generic `PROG` of the processor
   to pick one. To add a new program, write the `.s` file, assemble it, and add its machine
   code to `programs_pkg.vhd` with a new number.

The data memory starts with 5 at address 0, 7 at address 8 and 15 at address 16; the
programs use these values.

## Tests and results

All **17 testbenches pass with 0 errors** in ModelSim: one per component and one per processor.

| Test | What it checks | Result |
|---|---|---|
| `tb_alu` | Every ALU operation and the Zero flag | Pass |
| `tb_alu_control` | The ALU code for each ALUOp, funct3 and funct7 | Pass |
| `tb_control` | Control signals for each opcode | Pass |
| `tb_reg_file` | Reads, writes, `x0` stays 0 | Pass |
| `tb_imm_gen` | I / S / B / U / J immediates | Pass |
| `tb_data_mem` | 64-bit and byte reads and writes | Pass |
| `tb_instr_mem`, `tb_pc_reg`, `tb_adder64`, `tb_mux2`, `tb_mux3` | Fetch parts and multiplexers | Pass |
| `tb_if_id`, `tb_id_ex`, `tb_ex_mem`, `tb_mem_wb` | Pipeline registers hold until the clock edge and clear on reset | Pass |
| `tb_riscv_single` | p1_alu, p2_mem, p3_branch on the single-cycle processor | Pass, 17 register checks |
| `tb_riscv_pipeline` | All 10 pipeline programs, including the bonus ones and `p_final` | Pass, 61 register checks |

The processor testbenches check **78 register values** in total. I checked them in three ways:

- by hand, from the expected values written at the top of each `.s` file,
- with a small Python model of RISC-V that runs the same machine code,
- on the **Ripes** simulator: its single-cycle RV64 processor and its 5-stage pipeline without
  forwarding or hazard detection give the same 78 values (78/78 match). Without the `nop`s,
  the Ripes pipeline gets wrong answers, which shows the `nop`s are needed.

Waveform screenshots of every test are in `tests/screenshots/`, and the details are in
section 5 of the report.

## Part 2: Research

Comparison of RISC-V variants (pipeline depth, ISA extensions, area, power, clock,
execution model, target domain, OS support, openness), followed by answers to the four
questions in the brief. It is Part 2 (section 6) of [report/report.pdf](report/report.pdf).

## References

- D. A. Patterson and J. L. Hennessy, *Computer Organization and Design RISC-V Edition*, chapter 4
- *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*
- The research sources are listed in the References section of the report (37 sources).
