-- if_id.vhd
-- Pipeline register between IF and ID.
-- Holds the fetched instruction and its PC (the PC is needed later for the branch target).
-- On reset it is cleared: an all-zero instruction has no valid opcode, so the control
-- unit gives all zeros and it acts like a nop.

library ieee;
use ieee.std_logic_1164.all;

entity if_id is
    port (
        clk, reset : in  std_logic;
        pc_in      : in  std_logic_vector(63 downto 0);
        instr_in   : in  std_logic_vector(31 downto 0);
        pc_out     : out std_logic_vector(63 downto 0) := (others => '0');
        instr_out  : out std_logic_vector(31 downto 0) := (others => '0')
    );
end if_id;

architecture behavior of if_id is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pc_out    <= (others => '0');
                instr_out <= (others => '0');
            else
                pc_out    <= pc_in;
                instr_out <= instr_in;
            end if;
        end if;
    end process;
end behavior;
