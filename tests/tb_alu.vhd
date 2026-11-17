-- tb_alu.vhd
-- Tries every ALU operation and checks the zero flag.

library ieee;
use ieee.std_logic_1164.all;

entity tb_alu is
end tb_alu;

architecture test of tb_alu is

    component alu
        port (
            a, b   : in  std_logic_vector(63 downto 0);
            op     : in  std_logic_vector(3 downto 0);
            result : out std_logic_vector(63 downto 0);
            zero   : out std_logic
        );
    end component;

    signal a, b, result : std_logic_vector(63 downto 0);
    signal op           : std_logic_vector(3 downto 0);
    signal zero         : std_logic;

begin

    uut: alu port map (a => a, b => b, op => op, result => result, zero => zero);

    process
    begin
        a <= x"000000000000000C";   -- 12 = 1100
        b <= x"000000000000000A";   -- 10 = 1010

        op <= "0000";   -- AND
        wait for 10 ns;
        assert result = x"0000000000000008" report "12 AND 10 should be 8" severity error;

        op <= "0001";   -- OR
        wait for 10 ns;
        assert result = x"000000000000000E" report "12 OR 10 should be 14" severity error;

        op <= "0010";   -- add
        wait for 10 ns;
        assert result = x"0000000000000016" report "12 + 10 should be 22" severity error;
        assert zero = '0' report "zero should be 0 for 22" severity error;

        op <= "0110";   -- subtract
        wait for 10 ns;
        assert result = x"0000000000000002" report "12 - 10 should be 2" severity error;

        -- negative result
        a <= x"0000000000000003";
        b <= x"0000000000000005";
        wait for 10 ns;
        assert result = x"FFFFFFFFFFFFFFFE" report "3 - 5 should be -2" severity error;
        assert zero = '0' report "zero should be 0 for -2" severity error;

        -- equal numbers: this is what beq checks
        a <= x"0000000000000007";
        b <= x"0000000000000007";
        wait for 10 ns;
        assert result = x"0000000000000000" report "7 - 7 should be 0" severity error;
        assert zero = '1' report "zero should be 1 when equal" severity error;

        -- add with a negative immediate, like ld x1, -8(x2)
        op <= "0010";
        a <= x"0000000000000020";
        b <= x"FFFFFFFFFFFFFFF8";
        wait for 10 ns;
        assert result = x"0000000000000018" report "32 + (-8) should be 24" severity error;

        -- slt: signed compare
        op <= "0111";
        a <= x"0000000000000003";  b <= x"0000000000000005";
        wait for 10 ns;
        assert result = x"0000000000000001" report "3 < 5 should give 1" severity error;

        a <= x"0000000000000005";  b <= x"0000000000000003";
        wait for 10 ns;
        assert result = x"0000000000000000" report "5 < 3 should give 0" severity error;

        a <= x"0000000000000005";  b <= x"0000000000000005";
        wait for 10 ns;
        assert result = x"0000000000000000" report "5 < 5 should give 0" severity error;

        -- -1 < 1 is true when signed (as unsigned 0xFFFF... would be bigger)
        a <= x"FFFFFFFFFFFFFFFF";  b <= x"0000000000000001";
        wait for 10 ns;
        assert result = x"0000000000000001" report "-1 < 1 should give 1 (signed)" severity error;

        report "tb_alu finished";
        wait;
    end process;

end test;
