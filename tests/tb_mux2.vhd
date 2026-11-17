-- tb_mux2.vhd
-- Checks that the mux passes a when sel = 0 and b when sel = 1.

library ieee;
use ieee.std_logic_1164.all;

entity tb_mux2 is
end tb_mux2;

architecture test of tb_mux2 is

    component mux2
        port (
            a, b : in  std_logic_vector(63 downto 0);
            sel  : in  std_logic;
            y    : out std_logic_vector(63 downto 0)
        );
    end component;

    signal a, b, y : std_logic_vector(63 downto 0);
    signal sel     : std_logic;

begin

    uut: mux2 port map (a => a, b => b, sel => sel, y => y);

    process
    begin
        a <= x"1111111111111111";
        b <= x"2222222222222222";

        sel <= '0';
        wait for 10 ns;
        assert y = x"1111111111111111" report "sel=0 should give a" severity error;

        sel <= '1';
        wait for 10 ns;
        assert y = x"2222222222222222" report "sel=1 should give b" severity error;

        -- change a while b is selected, y must not move
        a <= x"AAAAAAAAAAAAAAAA";
        wait for 10 ns;
        assert y = x"2222222222222222" report "y changed with a while sel=1" severity error;

        report "tb_mux2 finished";
        wait;
    end process;

end test;
