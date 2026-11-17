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

    constant FOUR : std_logic_vector(63 downto 0) := x"0000000000000004";

    -- fetch
    signal pc, pc_next, pc_plus4 : std_logic_vector(63 downto 0);
    signal instr                 : std_logic_vector(31 downto 0);

begin

    ---------------------------------------------------------------- fetch
    pc_unit: pc_reg port map (clk => clk, reset => reset, pc_next => pc_next, pc => pc);

    pc_add4: adder64 port map (a => pc, b => FOUR, sum => pc_plus4);

    imem: instr_mem port map (addr => pc, instr => instr);

    -- for now the PC just moves to the next instruction
    pc_next <= pc_plus4;

    pc_out    <= pc;
    instr_out <= instr;

end structure;
