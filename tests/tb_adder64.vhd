-- tb_adder64.vhd
-- Checks the adder with the cases the processor really uses:
-- PC + 4, a forward branch, a backward branch (negative offset) and wrap-around.

library ieee;
use ieee.std_logic_1164.all;

entity tb_adder64 is
end tb_adder64;

architecture test of tb_adder64 is

    component adder64
        port (
            a, b : in  std_logic_vector(63 downto 0);
            sum  : out std_logic_vector(63 downto 0)
        );
    end component;

    signal a, b, sum : std_logic_vector(63 downto 0);

begin

    uut: adder64 port map (a => a, b => b, sum => sum);

    process
    begin
        -- first instruction: 0 + 4
        a <= x"0000000000000000";  b <= x"0000000000000004";
        wait for 10 ns;
        assert sum = x"0000000000000004" report "0 + 4 wrong" severity error;

        -- normal PC + 4
        a <= x"000000000000001C";  b <= x"0000000000000004";
        wait for 10 ns;
        assert sum = x"0000000000000020" report "0x1C + 4 wrong" severity error;

        -- forward branch: PC 0x10, offset +8
        a <= x"0000000000000010";  b <= x"0000000000000008";
        wait for 10 ns;
        assert sum = x"0000000000000018" report "forward branch wrong" severity error;

        -- backward branch: PC 0x20, offset -12 (0xFFFFFFF4)
        a <= x"0000000000000020";  b <= x"FFFFFFFFFFFFFFF4";
        wait for 10 ns;
        assert sum = x"0000000000000014" report "backward branch wrong" severity error;

        -- top of the address space wraps to 0
        a <= x"FFFFFFFFFFFFFFFC";  b <= x"0000000000000004";
        wait for 10 ns;
        assert sum = x"0000000000000000" report "wrap-around wrong" severity error;

        report "tb_adder64 finished";
        wait;
    end process;

end test;
