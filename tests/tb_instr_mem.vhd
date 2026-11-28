-- tb_instr_mem.vhd
-- Reads the program back at addresses 0, 4, 8, 12 and checks an empty slot is a nop.

library ieee;
use ieee.std_logic_1164.all;

entity tb_instr_mem is
end tb_instr_mem;

architecture test of tb_instr_mem is

    component instr_mem
        port (
            addr  : in  std_logic_vector(63 downto 0);
            instr : out std_logic_vector(31 downto 0)
        );
    end component;

    signal addr  : std_logic_vector(63 downto 0) := (others => '0');
    signal instr : std_logic_vector(31 downto 0);

begin

    uut: instr_mem port map (addr => addr, instr => instr);

    process
    begin
        addr <= x"0000000000000000";
        wait for 10 ns;
        assert instr = x"00003083" report "address 0 should be ld x1" severity error;

        addr <= x"0000000000000004";
        wait for 10 ns;
        assert instr = x"00803103" report "address 4 should be ld x2" severity error;

        addr <= x"0000000000000008";
        wait for 10 ns;
        assert instr = x"002081B3" report "address 8 should be add" severity error;

        addr <= x"000000000000000C";
        wait for 10 ns;
        assert instr = x"00303823" report "address 12 should be sd" severity error;

        -- nothing stored here, should read a nop
        addr <= x"0000000000000020";
        wait for 10 ns;
        assert instr = x"00000013" report "empty slot should be a nop" severity error;

        report "tb_instr_mem finished";
        wait;
    end process;

end test;
