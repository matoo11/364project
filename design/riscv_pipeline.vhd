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
        PROG : integer := 1   -- which test program is in the instruction memory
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

    constant FOUR : std_logic_vector(63 downto 0) := x"0000000000000004";

    -- IF
    signal if_pc, if_pc_next, if_pc_plus4 : std_logic_vector(63 downto 0);
    signal if_instr                       : std_logic_vector(31 downto 0);

    -- ID (outputs of IF/ID)
    signal id_pc    : std_logic_vector(63 downto 0);
    signal id_instr : std_logic_vector(31 downto 0);

begin

    ---------------------------------------------------------------- IF
    pc_unit: pc_reg port map (clk => clk, reset => reset, pc_next => if_pc_next, pc => if_pc);

    pc_add4: adder64 port map (a => if_pc, b => FOUR, sum => if_pc_plus4);

    imem: instr_mem generic map (PROG => PROG) port map (addr => if_pc, instr => if_instr);

    -- for now the PC just moves to the next instruction
    if_pc_next <= if_pc_plus4;

    pc_out    <= if_pc;
    instr_out <= if_instr;

    ---------------------------------------------------------------- IF/ID
    ifid: if_id port map (
        clk => clk, reset => reset,
        pc_in => if_pc, instr_in => if_instr,
        pc_out => id_pc, instr_out => id_instr
    );

    dbg_val <= (others => '0');   -- the register file is added in the ID stage

end structure;
