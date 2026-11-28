-- reg_file.vhd
-- Register file: 32 registers of 64 bits, x0 is always 0.
-- Two registers are read at the same time (rs1, rs2), one is written (rd).
--
-- Like the textbook, a register is written in the first half of the clock cycle
-- and read in the second half: the write happens on the FALLING edge, so an
-- instruction in ID can already read a value that WB writes in the same cycle.
--
-- dbg_sel / dbg_val is a third read port that is only used to look at the
-- registers from the testbench (or on the board). The processor never uses it.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity reg_file is
    port (
        clk       : in  std_logic;
        reg_write : in  std_logic;
        rs1       : in  std_logic_vector(4 downto 0);
        rs2       : in  std_logic_vector(4 downto 0);
        rd        : in  std_logic_vector(4 downto 0);
        wd        : in  std_logic_vector(63 downto 0);   -- data to write into rd
        rd1       : out std_logic_vector(63 downto 0) := (others => '0');   -- value of rs1
        rd2       : out std_logic_vector(63 downto 0) := (others => '0');   -- value of rs2
        dbg_sel   : in  std_logic_vector(4 downto 0);
        dbg_val   : out std_logic_vector(63 downto 0) := (others => '0')
    );
end reg_file;

architecture behavior of reg_file is

    type reg_array is array (0 to 31) of std_logic_vector(63 downto 0);
    signal regs : reg_array := (others => (others => '0'));

begin

    process (clk)
    begin
        if falling_edge(clk) then
            -- never write x0
            if reg_write = '1' and rd /= "00000" then
                regs(to_integer(unsigned(rd))) <= wd;
            end if;
        end if;
    end process;

    rd1 <= regs(to_integer(unsigned(rs1)));
    rd2 <= regs(to_integer(unsigned(rs2)));

    dbg_val <= regs(to_integer(unsigned(dbg_sel)));

end behavior;
