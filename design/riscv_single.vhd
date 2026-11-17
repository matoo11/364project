-- riscv_single.vhd
-- Single-cycle RISC-V processor (the "Full Datapath" slide of chapter 4).
-- Every instruction is fetched, decoded, executed and written back in one clock cycle.
-- This is the backup design; the pipelined one is built from the same parts.

library ieee;
use ieee.std_logic_1164.all;
use work.riscv_pkg.all;

entity riscv_single is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        -- outputs to watch in the simulation
        pc_out    : out std_logic_vector(63 downto 0);
        instr_out : out std_logic_vector(31 downto 0)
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
        port (
            addr  : in  std_logic_vector(63 downto 0);
            instr : out std_logic_vector(31 downto 0)
        );
    end component;

    component control
        port (
            opcode                         : in  std_logic_vector(6 downto 0);
            alu_src, mem_to_reg, reg_write : out std_logic;
            mem_read, mem_write, branch    : out std_logic;
            alu_op                         : out std_logic_vector(1 downto 0)
        );
    end component;

    component reg_file
        port (
            clk, reg_write : in  std_logic;
            rs1, rs2, rd   : in  std_logic_vector(4 downto 0);
            wd             : in  std_logic_vector(63 downto 0);
            rd1, rd2       : out std_logic_vector(63 downto 0)
        );
    end component;

    component imm_gen
        port (
            instr : in  std_logic_vector(31 downto 0);
            imm   : out std_logic_vector(63 downto 0)
        );
    end component;

    constant FOUR : std_logic_vector(63 downto 0) := x"0000000000000004";

    -- fetch
    signal pc, pc_next, pc_plus4 : std_logic_vector(63 downto 0);
    signal instr                 : std_logic_vector(31 downto 0);

    -- decode
    signal alu_src, mem_to_reg, reg_write, mem_read, mem_write, branch : std_logic;
    signal alu_op     : std_logic_vector(1 downto 0);
    signal rd1, rd2   : std_logic_vector(63 downto 0);   -- values of rs1 and rs2
    signal imm        : std_logic_vector(63 downto 0);
    signal write_data : std_logic_vector(63 downto 0);   -- what goes back into rd

begin

    ---------------------------------------------------------------- fetch
    pc_unit: pc_reg port map (clk => clk, reset => reset, pc_next => pc_next, pc => pc);

    pc_add4: adder64 port map (a => pc, b => FOUR, sum => pc_plus4);

    imem: instr_mem port map (addr => pc, instr => instr);

    -- for now the PC just moves to the next instruction
    pc_next <= pc_plus4;

    ---------------------------------------------------------------- decode
    ctrl: control port map (
        opcode     => instr(6 downto 0),
        alu_src    => alu_src,
        mem_to_reg => mem_to_reg,
        reg_write  => reg_write,
        mem_read   => mem_read,
        mem_write  => mem_write,
        branch     => branch,
        alu_op     => alu_op
    );

    regs: reg_file port map (
        clk       => clk,
        reg_write => reg_write,
        rs1       => instr(19 downto 15),
        rs2       => instr(24 downto 20),
        rd        => instr(11 downto 7),
        wd        => write_data,
        rd1       => rd1,
        rd2       => rd2
    );

    immgen: imm_gen port map (instr => instr, imm => imm);

    -- write-back is not connected yet
    write_data <= (others => '0');

    pc_out    <= pc;
    instr_out <= instr;

end structure;
