-- tb_adder32.vhd
-- Checks the adder with the cases the processor really uses:
-- PC + 4, a forward branch, a backward branch (negative offset) and wrap-around.

library ieee;
use ieee.std_logic_1164.all;

entity tb_adder32 is
end tb_adder32;

architecture test of tb_adder32 is

    component adder32
        port (
            a, b : in  std_logic_vector(31 downto 0);
            sum  : out std_logic_vector(31 downto 0)
        );
    end component;

    signal a, b, sum : std_logic_vector(31 downto 0);

begin

    uut: adder32 port map (a => a, b => b, sum => sum);

    process
    begin
        -- first instruction: 0 + 4
        a <= x"00000000";  b <= x"00000004";
        wait for 10 ns;
        assert sum = x"00000004" report "0 + 4 wrong" severity error;

        -- normal PC + 4
        a <= x"0000001C";  b <= x"00000004";
        wait for 10 ns;
        assert sum = x"00000020" report "0x1C + 4 wrong" severity error;

        -- forward branch: PC 0x10, offset +8
        a <= x"00000010";  b <= x"00000008";
        wait for 10 ns;
        assert sum = x"00000018" report "forward branch wrong" severity error;

        -- backward branch: PC 0x20, offset -12 (0xFFFFFFF4)
        a <= x"00000020";  b <= x"FFFFFFF4";
        wait for 10 ns;
        assert sum = x"00000014" report "backward branch wrong" severity error;

        -- top of the address space wraps to 0
        a <= x"FFFFFFFC";  b <= x"00000004";
        wait for 10 ns;
        assert sum = x"00000000" report "wrap-around wrong" severity error;

        report "tb_adder32 finished";
        wait;
    end process;

end test;
