-- tb_mux3.vhd
-- Tries every value of sel on the 3-to-1 mux.

library ieee;
use ieee.std_logic_1164.all;

entity tb_mux3 is
end tb_mux3;

architecture test of tb_mux3 is

    component mux3
        port (
            a, b, c : in  std_logic_vector(63 downto 0);
            sel     : in  std_logic_vector(1 downto 0);
            y       : out std_logic_vector(63 downto 0)
        );
    end component;

    signal a, b, c, y : std_logic_vector(63 downto 0);
    signal sel        : std_logic_vector(1 downto 0);

begin

    uut: mux3 port map (a => a, b => b, c => c, sel => sel, y => y);

    process
    begin
        a <= x"000000000000000A";
        b <= x"000000000000000B";
        c <= x"000000000000000C";

        sel <= "00";
        wait for 10 ns;
        assert y = x"000000000000000A" report "sel=00 should give a" severity error;

        sel <= "01";
        wait for 10 ns;
        assert y = x"000000000000000B" report "sel=01 should give b" severity error;

        sel <= "10";
        wait for 10 ns;
        assert y = x"000000000000000C" report "sel=10 should give c" severity error;

        sel <= "11";
        wait for 10 ns;
        assert y = x"000000000000000C" report "sel=11 should also give c" severity error;

        report "tb_mux3 finished";
        wait;
    end process;

end test;
