-- pc_reg.vhd
-- Program counter. Takes pc_next on every rising clock edge.
-- reset is synchronous: on the next edge the PC goes back to 0 (first instruction).

library ieee;
use ieee.std_logic_1164.all;

entity pc_reg is
    port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        pc_next : in  std_logic_vector(63 downto 0);
        pc      : out std_logic_vector(63 downto 0) := (others => '0')
    );
end pc_reg;

architecture behavior of pc_reg is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pc <= (others => '0');
            else
                pc <= pc_next;
            end if;
        end if;
    end process;
end behavior;
