-- riscv_single.vhd
-- Single-cycle RISC-V processor (the "Full Datapath" slide of chapter 4).
-- Every instruction is fetched, decoded, executed and written back in one clock cycle.
-- This is the backup design; the pipelined one is built from the same parts.

library ieee;
use ieee.std_logic_1164.all;
use work.riscv_pkg.all;

entity riscv_single is
    generic (
        PROG : integer := 1   -- which test program is in the instruction memory
    );
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        -- outputs to watch in the simulation
        pc_out    : out std_logic_vector(63 downto 0);
        instr_out : out std_logic_vector(31 downto 0);
        -- read any register: put its number on dbg_reg, the value comes out on dbg_val
        dbg_reg   : in  std_logic_vector(4 downto 0);
        dbg_val   : out std_logic_vector(63 downto 0)
    );
end riscv_single;

architecture structure of riscv_single is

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

    constant FOUR : std_logic_vector(63 downto 0) := x"0000000000000004";
    constant ZEROS : std_logic_vector(63 downto 0) := (others => '0');

    -- fetch
    signal pc, pc_next, pc_plus4 : std_logic_vector(63 downto 0);
    signal instr                 : std_logic_vector(31 downto 0);

    -- decode
    signal alu_src, reg_write, mem_read, mem_write, branch : std_logic;
    signal mem_to_reg : std_logic_vector(1 downto 0);
    signal alu_op     : std_logic_vector(1 downto 0);
    signal lui        : std_logic;
    signal jump       : std_logic;
    signal rd1, rd2   : std_logic_vector(63 downto 0);   -- values of rs1 and rs2
    signal imm        : std_logic_vector(63 downto 0);
    signal write_data : std_logic_vector(63 downto 0);   -- what goes back into rd

    -- execute
    signal alu_ctrl      : std_logic_vector(3 downto 0);
    signal alu_a, alu_b  : std_logic_vector(63 downto 0);
    signal alu_result    : std_logic_vector(63 downto 0);
    signal zero          : std_logic;
    signal imm_shifted   : std_logic_vector(63 downto 0);
    signal branch_target : std_logic_vector(63 downto 0);
    signal pc_src        : std_logic;

    -- memory
    signal mem_data : std_logic_vector(63 downto 0);   -- value loaded by ld

begin

    ---------------------------------------------------------------- fetch
    pc_unit: pc_reg port map (clk => clk, reset => reset, pc_next => pc_next, pc => pc);

    pc_add4: adder64 port map (a => pc, b => FOUR, sum => pc_plus4);

    imem: instr_mem generic map (PROG => PROG) port map (addr => pc, instr => instr);

    -- PC + 4, or the branch target when the branch is taken
    pc_mux: mux2 port map (a => pc_plus4, b => branch_target, sel => pc_src, y => pc_next);

    ---------------------------------------------------------------- decode
    ctrl: control port map (
        opcode     => instr(6 downto 0),
        alu_src    => alu_src,
        mem_to_reg => mem_to_reg,
        reg_write  => reg_write,
        mem_read   => mem_read,
        mem_write  => mem_write,
        branch     => branch,
        alu_op     => alu_op,
        lui        => lui,
        jump       => jump
    );

    regs: reg_file port map (
        clk       => clk,
        reg_write => reg_write,
        rs1       => instr(19 downto 15),
        rs2       => instr(24 downto 20),
        rd        => instr(11 downto 7),
        wd        => write_data,
        rd1       => rd1,
        rd2       => rd2,
        dbg_sel   => dbg_reg,
        dbg_val   => dbg_val
    );

    immgen: imm_gen port map (instr => instr, imm => imm);

    ---------------------------------------------------------------- execute
    aluctl: alu_control port map (
        alu_op   => alu_op,
        funct3   => instr(14 downto 12),
        funct7b5 => instr(30),
        op       => alu_ctrl
    );

    -- second ALU input: rs2 (R-type, beq) or the immediate (ld, sd)
    alusrc_mux: mux2 port map (a => rd2, b => imm, sel => alu_src, y => alu_b);

    -- first ALU input: rs1, or 0 for lui (so the ALU gives 0 + imm)
    lui_mux: mux2 port map (a => rd1, b => ZEROS, sel => lui, y => alu_a);

    alu_unit: alu port map (a => alu_a, b => alu_b, op => alu_ctrl, result => alu_result, zero => zero);

    -- branch target = PC + (imm shifted left 1), the "Shift left 1" box on the slides
    imm_shifted <= imm(62 downto 0) & '0';
    branch_add: adder64 port map (a => pc, b => imm_shifted, sum => branch_target);

    -- take the branch for beq when the registers are equal (zero = 1)
    -- and for bne when they are not (zero = 0); funct3 bit 0 is 0 for beq, 1 for bne
    -- jal always jumps
    pc_src <= jump or (branch and (zero xor instr(12)));

    ---------------------------------------------------------------- memory
    -- the ALU result is the address, rs2 is the value sd stores
    dmem: data_mem port map (
        clk       => clk,
        addr      => alu_result,
        wd        => rd2,
        mem_read  => mem_read,
        mem_write => mem_write,
        funct3    => instr(14 downto 12),   -- 011 ld/sd, 000 lb/sb
        rd        => mem_data
    );

    ---------------------------------------------------------------- write-back
    -- ALU result (00), the loaded value for ld (01), or PC + 4 for jal (10)
    wb_mux: mux3 port map (a => alu_result, b => mem_data, c => pc_plus4, sel => mem_to_reg, y => write_data);

    pc_out    <= pc;
    instr_out <= instr;

end structure;
