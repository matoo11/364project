-- riscv_pipeline.vhd
-- 5-stage pipelined RISC-V processor (the "RISC-V Pipelined Datapath" slides of chapter 4).
--   IF -> IF/ID -> ID -> ID/EX -> EX -> EX/MEM -> MEM -> MEM/WB -> WB
-- There is no hazard handling (no forwarding, no stalls): the programs put nops
-- between instructions that depend on each other, and after branches.

library ieee;
use ieee.std_logic_1164.all;
use work.riscv_pkg.all;

entity riscv_pipeline is
    generic (
        PROG : integer := 13  -- which program is in the instruction memory (13 = p_final.s)
    );
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        -- outputs to watch in the simulation
        pc_out    : out std_logic_vector(63 downto 0);   -- PC of the instruction in IF
        instr_out : out std_logic_vector(31 downto 0);   -- instruction in IF
        -- read any register: put its number on dbg_reg, the value comes out on dbg_val
        dbg_reg   : in  std_logic_vector(4 downto 0);
        dbg_val   : out std_logic_vector(63 downto 0)
    );
end riscv_pipeline;

architecture structure of riscv_pipeline is

    component pc_reg
        port (
            clk, reset : in  std_logic;
            pc_next    : in  std_logic_vector(63 downto 0);
            pc         : out std_logic_vector(63 downto 0)
        );
    end component;

    component adder64
        port (
            a, b : in  std_logic_vector(63 downto 0);
            sum  : out std_logic_vector(63 downto 0)
        );
    end component;

    component instr_mem
        generic (PROG : integer);
        port (
            addr  : in  std_logic_vector(63 downto 0);
            instr : out std_logic_vector(31 downto 0)
        );
    end component;

    component if_id
        port (
            clk, reset : in  std_logic;
            pc_in      : in  std_logic_vector(63 downto 0);
            instr_in   : in  std_logic_vector(31 downto 0);
            pc_out     : out std_logic_vector(63 downto 0);
            instr_out  : out std_logic_vector(31 downto 0)
        );
    end component;

    component control
        port (
            opcode                         : in  std_logic_vector(6 downto 0);
            alu_src, reg_write             : out std_logic;
            mem_to_reg                     : out std_logic_vector(1 downto 0);
            mem_read, mem_write, branch    : out std_logic;
            alu_op                         : out std_logic_vector(1 downto 0);
            lui                            : out std_logic;
            jump                           : out std_logic
        );
    end component;

    component reg_file
        port (
            clk, reg_write : in  std_logic;
            rs1, rs2, rd   : in  std_logic_vector(4 downto 0);
            wd             : in  std_logic_vector(63 downto 0);
            rd1, rd2       : out std_logic_vector(63 downto 0);
            dbg_sel        : in  std_logic_vector(4 downto 0);
            dbg_val        : out std_logic_vector(63 downto 0)
        );
    end component;

    component imm_gen
        port (
            instr : in  std_logic_vector(31 downto 0);
            imm   : out std_logic_vector(63 downto 0)
        );
    end component;

    component id_ex
        port (
            clk, reset : in std_logic;
            reg_write_in  : in std_logic;
            mem_to_reg_in : in std_logic_vector(1 downto 0);
            mem_read_in, mem_write_in, branch_in, jump_in : in std_logic;
            alu_src_in : in std_logic;
            alu_op_in  : in std_logic_vector(1 downto 0);
            lui_in     : in std_logic;
            pc_in, rd1_in, rd2_in, imm_in : in std_logic_vector(63 downto 0);
            funct3_in   : in std_logic_vector(2 downto 0);
            funct7b5_in : in std_logic;
            rd_in       : in std_logic_vector(4 downto 0);
            reg_write_out  : out std_logic;
            mem_to_reg_out : out std_logic_vector(1 downto 0);
            mem_read_out, mem_write_out, branch_out, jump_out : out std_logic;
            alu_src_out : out std_logic;
            alu_op_out  : out std_logic_vector(1 downto 0);
            lui_out     : out std_logic;
            pc_out, rd1_out, rd2_out, imm_out : out std_logic_vector(63 downto 0);
            funct3_out   : out std_logic_vector(2 downto 0);
            funct7b5_out : out std_logic;
            rd_out       : out std_logic_vector(4 downto 0)
        );
    end component;

    component alu_control
        port (
            alu_op   : in  std_logic_vector(1 downto 0);
            funct3   : in  std_logic_vector(2 downto 0);
            funct7b5 : in  std_logic;
            op       : out std_logic_vector(3 downto 0)
        );
    end component;

    component alu
        port (
            a, b   : in  std_logic_vector(63 downto 0);
            op     : in  std_logic_vector(3 downto 0);
            result : out std_logic_vector(63 downto 0);
            zero   : out std_logic
        );
    end component;

    component mux2
        port (
            a, b : in  std_logic_vector(63 downto 0);
            sel  : in  std_logic;
            y    : out std_logic_vector(63 downto 0)
        );
    end component;

    component ex_mem
        port (
            clk, reset : in std_logic;
            reg_write_in  : in std_logic;
            mem_to_reg_in : in std_logic_vector(1 downto 0);
            mem_read_in, mem_write_in, branch_in, jump_in : in std_logic;
            branch_target_in : in std_logic_vector(63 downto 0);
            zero_in          : in std_logic;
            alu_result_in    : in std_logic_vector(63 downto 0);
            rd2_in           : in std_logic_vector(63 downto 0);
            rd_in            : in std_logic_vector(4 downto 0);
            funct3_in        : in std_logic_vector(2 downto 0);
            pc4_in           : in std_logic_vector(63 downto 0);
            reg_write_out  : out std_logic;
            mem_to_reg_out : out std_logic_vector(1 downto 0);
            mem_read_out, mem_write_out, branch_out, jump_out : out std_logic;
            branch_target_out : out std_logic_vector(63 downto 0);
            zero_out          : out std_logic;
            alu_result_out    : out std_logic_vector(63 downto 0);
            rd2_out           : out std_logic_vector(63 downto 0);
            rd_out            : out std_logic_vector(4 downto 0);
            funct3_out        : out std_logic_vector(2 downto 0);
            pc4_out           : out std_logic_vector(63 downto 0)
        );
    end component;

    component mux3
        port (
            a, b, c : in  std_logic_vector(63 downto 0);
            sel     : in  std_logic_vector(1 downto 0);
            y       : out std_logic_vector(63 downto 0)
        );
    end component;

    component data_mem
        port (
            clk                 : in  std_logic;
            addr, wd            : in  std_logic_vector(63 downto 0);
            mem_read, mem_write : in  std_logic;
            funct3              : in  std_logic_vector(2 downto 0);
            rd                  : out std_logic_vector(63 downto 0)
        );
    end component;

    component mem_wb
        port (
            clk, reset : in std_logic;
            reg_write_in  : in std_logic;
            mem_to_reg_in : in std_logic_vector(1 downto 0);
            mem_data_in, alu_result_in  : in std_logic_vector(63 downto 0);
            rd_in  : in std_logic_vector(4 downto 0);
            pc4_in : in std_logic_vector(63 downto 0);
            reg_write_out  : out std_logic;
            mem_to_reg_out : out std_logic_vector(1 downto 0);
            mem_data_out, alu_result_out  : out std_logic_vector(63 downto 0);
            rd_out  : out std_logic_vector(4 downto 0);
            pc4_out : out std_logic_vector(63 downto 0)
        );
    end component;

    constant FOUR : std_logic_vector(63 downto 0) := x"0000000000000004";
    constant ZEROS : std_logic_vector(63 downto 0) := (others => '0');

    -- IF
    signal if_pc, if_pc_next, if_pc_plus4 : std_logic_vector(63 downto 0);
    signal if_instr                       : std_logic_vector(31 downto 0);

    -- ID (outputs of IF/ID)
    signal id_pc    : std_logic_vector(63 downto 0);
    signal id_instr : std_logic_vector(31 downto 0);
    signal id_alu_src, id_reg_write : std_logic;
    signal id_mem_to_reg : std_logic_vector(1 downto 0);
    signal id_mem_read, id_mem_write, id_branch    : std_logic;
    signal id_alu_op   : std_logic_vector(1 downto 0);
    signal id_lui      : std_logic;
    signal id_jump     : std_logic;
    signal id_rd1, id_rd2, id_imm : std_logic_vector(63 downto 0);

    -- EX (outputs of ID/EX)
    signal ex_reg_write  : std_logic;
    signal ex_mem_to_reg : std_logic_vector(1 downto 0);
    signal ex_pc4        : std_logic_vector(63 downto 0);   -- return address for jal
    signal ex_mem_read, ex_mem_write, ex_branch   : std_logic;
    signal ex_alu_src : std_logic;
    signal ex_alu_op  : std_logic_vector(1 downto 0);
    signal ex_lui     : std_logic;
    signal ex_jump    : std_logic;
    signal ex_pc, ex_rd1, ex_rd2, ex_imm : std_logic_vector(63 downto 0);
    signal ex_funct3   : std_logic_vector(2 downto 0);
    signal ex_funct7b5 : std_logic;
    signal ex_rd       : std_logic_vector(4 downto 0);
    signal ex_alu_ctrl      : std_logic_vector(3 downto 0);
    signal ex_alu_a         : std_logic_vector(63 downto 0);
    signal ex_alu_b         : std_logic_vector(63 downto 0);
    signal ex_alu_result    : std_logic_vector(63 downto 0);
    signal ex_zero          : std_logic;
    signal ex_cond          : std_logic;   -- 1 = the branch condition is true
    signal ex_imm_shifted   : std_logic_vector(63 downto 0);
    signal ex_branch_target : std_logic_vector(63 downto 0);

    -- MEM (outputs of EX/MEM)
    signal mem_reg_write  : std_logic;
    signal mem_mem_to_reg : std_logic_vector(1 downto 0);
    signal mem_pc4        : std_logic_vector(63 downto 0);
    signal mem_mem_read, mem_mem_write, mem_branch : std_logic;
    signal mem_branch_target : std_logic_vector(63 downto 0);
    signal mem_zero          : std_logic;
    signal mem_alu_result    : std_logic_vector(63 downto 0);
    signal mem_rd2           : std_logic_vector(63 downto 0);
    signal mem_rd            : std_logic_vector(4 downto 0);
    signal mem_funct3        : std_logic_vector(2 downto 0);   -- size for the data memory
    signal mem_data          : std_logic_vector(63 downto 0);   -- value loaded by ld
    signal mem_pc_src        : std_logic;                       -- 1 = take the branch
    signal mem_jump          : std_logic;

    -- WB (outputs of MEM/WB)
    signal wb_mem_to_reg  : std_logic_vector(1 downto 0);
    signal wb_pc4         : std_logic_vector(63 downto 0);
    signal wb_mem_data    : std_logic_vector(63 downto 0);
    signal wb_alu_result  : std_logic_vector(63 downto 0);

    -- WB (what gets written back into the register file)
    signal wb_reg_write : std_logic;
    signal wb_rd        : std_logic_vector(4 downto 0);
    signal wb_data      : std_logic_vector(63 downto 0);

begin

    ---------------------------------------------------------------- IF
    pc_unit: pc_reg port map (clk => clk, reset => reset, pc_next => if_pc_next, pc => if_pc);

    pc_add4: adder64 port map (a => if_pc, b => FOUR, sum => if_pc_plus4);

    imem: instr_mem generic map (PROG => PROG) port map (addr => if_pc, instr => if_instr);

    -- PC + 4, or the branch target when the branch in MEM is taken
    pc_mux: mux2 port map (a => if_pc_plus4, b => mem_branch_target, sel => mem_pc_src, y => if_pc_next);

    pc_out    <= if_pc;
    instr_out <= if_instr;

    ---------------------------------------------------------------- IF/ID
    ifid: if_id port map (
        clk => clk, reset => reset,
        pc_in => if_pc, instr_in => if_instr,
        pc_out => id_pc, instr_out => id_instr
    );

    ---------------------------------------------------------------- ID
    ctrl: control port map (
        opcode     => id_instr(6 downto 0),
        alu_src    => id_alu_src,
        mem_to_reg => id_mem_to_reg,
        reg_write  => id_reg_write,
        mem_read   => id_mem_read,
        mem_write  => id_mem_write,
        branch     => id_branch,
        alu_op     => id_alu_op,
        lui        => id_lui,
        jump       => id_jump
    );

    -- reads rs1 and rs2 for the instruction in ID; the write port is used by WB
    regs: reg_file port map (
        clk       => clk,
        reg_write => wb_reg_write,
        rs1       => id_instr(19 downto 15),
        rs2       => id_instr(24 downto 20),
        rd        => wb_rd,
        wd        => wb_data,
        rd1       => id_rd1,
        rd2       => id_rd2,
        dbg_sel   => dbg_reg,
        dbg_val   => dbg_val
    );

    immgen: imm_gen port map (instr => id_instr, imm => id_imm);


    ---------------------------------------------------------------- ID/EX
    idex: id_ex port map (
        clk => clk, reset => reset,
        reg_write_in => id_reg_write, mem_to_reg_in => id_mem_to_reg,
        mem_read_in => id_mem_read, mem_write_in => id_mem_write, branch_in => id_branch,
        jump_in => id_jump,
        alu_src_in => id_alu_src, alu_op_in => id_alu_op, lui_in => id_lui,
        pc_in => id_pc, rd1_in => id_rd1, rd2_in => id_rd2, imm_in => id_imm,
        funct3_in => id_instr(14 downto 12), funct7b5_in => id_instr(30),
        rd_in => id_instr(11 downto 7),
        reg_write_out => ex_reg_write, mem_to_reg_out => ex_mem_to_reg,
        mem_read_out => ex_mem_read, mem_write_out => ex_mem_write, branch_out => ex_branch,
        jump_out => ex_jump,
        alu_src_out => ex_alu_src, alu_op_out => ex_alu_op, lui_out => ex_lui,
        pc_out => ex_pc, rd1_out => ex_rd1, rd2_out => ex_rd2, imm_out => ex_imm,
        funct3_out => ex_funct3, funct7b5_out => ex_funct7b5, rd_out => ex_rd
    );

    ---------------------------------------------------------------- EX
    aluctl: alu_control port map (
        alu_op => ex_alu_op, funct3 => ex_funct3, funct7b5 => ex_funct7b5, op => ex_alu_ctrl
    );

    -- second ALU input: rs2 (R-type, beq) or the immediate (ld, sd)
    alusrc_mux: mux2 port map (a => ex_rd2, b => ex_imm, sel => ex_alu_src, y => ex_alu_b);

    -- first ALU input: rs1, or 0 for lui (so the ALU gives 0 + imm)
    lui_mux: mux2 port map (a => ex_rd1, b => ZEROS, sel => ex_lui, y => ex_alu_a);

    alu_unit: alu port map (
        a => ex_alu_a, b => ex_alu_b, op => ex_alu_ctrl, result => ex_alu_result, zero => ex_zero
    );

    -- beq branches when the registers are equal (zero = 1), bne when they are not;
    -- funct3 bit 0 is 0 for beq and 1 for bne
    ex_cond <= ex_zero xor ex_funct3(0);

    -- PC + 4 of this instruction, written back by jal
    pc4_add: adder64 port map (a => ex_pc, b => FOUR, sum => ex_pc4);

    -- branch target = PC of the branch + (imm shifted left 1)
    ex_imm_shifted <= ex_imm(62 downto 0) & '0';
    branch_add: adder64 port map (a => ex_pc, b => ex_imm_shifted, sum => ex_branch_target);

    ---------------------------------------------------------------- EX/MEM
    exmem: ex_mem port map (
        clk => clk, reset => reset,
        reg_write_in => ex_reg_write, mem_to_reg_in => ex_mem_to_reg,
        mem_read_in => ex_mem_read, mem_write_in => ex_mem_write, branch_in => ex_branch,
        jump_in => ex_jump,
        branch_target_in => ex_branch_target, zero_in => ex_cond,
        alu_result_in => ex_alu_result, rd2_in => ex_rd2, rd_in => ex_rd, funct3_in => ex_funct3,
        pc4_in => ex_pc4,
        reg_write_out => mem_reg_write, mem_to_reg_out => mem_mem_to_reg,
        mem_read_out => mem_mem_read, mem_write_out => mem_mem_write, branch_out => mem_branch,
        jump_out => mem_jump,
        branch_target_out => mem_branch_target, zero_out => mem_zero,
        alu_result_out => mem_alu_result, rd2_out => mem_rd2, rd_out => mem_rd,
        funct3_out => mem_funct3, pc4_out => mem_pc4
    );

    ---------------------------------------------------------------- MEM
    dmem: data_mem port map (
        clk       => clk,
        addr      => mem_alu_result,
        wd        => mem_rd2,
        mem_read  => mem_mem_read,
        mem_write => mem_mem_write,
        funct3    => mem_funct3,   -- 011 ld/sd, 000 lb/sb
        rd        => mem_data
    );

    -- the branch is decided here, in MEM (slide 86). The 3 instructions fetched after
    -- it are already in the pipeline, so the programs put 3 nops after every branch.
    -- jal always jumps, a branch only when its condition is true
    mem_pc_src <= mem_jump or (mem_branch and mem_zero);

    ---------------------------------------------------------------- MEM/WB
    memwb: mem_wb port map (
        clk => clk, reset => reset,
        reg_write_in => mem_reg_write, mem_to_reg_in => mem_mem_to_reg,
        mem_data_in => mem_data, alu_result_in => mem_alu_result, rd_in => mem_rd,
        pc4_in => mem_pc4,
        reg_write_out => wb_reg_write, mem_to_reg_out => wb_mem_to_reg,
        mem_data_out => wb_mem_data, alu_result_out => wb_alu_result, rd_out => wb_rd,
        pc4_out => wb_pc4
    );

    ---------------------------------------------------------------- WB
    -- ALU result (00), the loaded value for ld (01), or PC + 4 for jal (10).
    -- wb_rd and wb_reg_write come from MEM/WB, so the register written is the one of
    -- the instruction that is finishing, not the one being decoded (slide 61).
    wb_mux: mux3 port map (a => wb_alu_result, b => wb_mem_data, c => wb_pc4, sel => wb_mem_to_reg, y => wb_data);

end structure;
