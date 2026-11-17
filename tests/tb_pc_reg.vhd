-- tb_pc_reg.vhd
-- Checks that the PC resets to 0, loads pc_next on the rising edge,
-- and keeps its value between edges.

library ieee;
use ieee.std_logic_1164.all;

entity tb_pc_reg is
end tb_pc_reg;

architecture test of tb_pc_reg is

    component pc_reg
        port (
            clk, reset : in  std_logic;
            pc_next    : in  std_logic_vector(63 downto 0);
            pc         : out std_logic_vector(63 downto 0)
        );
    end component;

    signal clk     : std_logic := '0';
    signal reset   : std_logic := '1';
    signal pc_next : std_logic_vector(63 downto 0) := x"0000000000000040";
    signal pc      : std_logic_vector(63 downto 0);
    signal done    : boolean := false;

begin

    uut: pc_reg port map (clk => clk, reset => reset, pc_next => pc_next, pc => pc);

    -- 10 ns clock, stops when the test is done
    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        -- reset wins over pc_next
        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc = x"0000000000000000" report "PC should be 0 after reset" severity error;

        reset <= '0';
        pc_next <= x"0000000000000004";
        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc = x"0000000000000004" report "PC did not load 4" severity error;

        -- change pc_next in the middle of the cycle: PC must wait for the edge
        pc_next <= x"0000000000000008";
        wait for 2 ns;
        assert pc = x"0000000000000004" report "PC changed before the clock edge" severity error;

        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc = x"0000000000000008" report "PC did not load 8" severity error;

        -- reset again in the middle of a program
        reset <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc = x"0000000000000000" report "PC should go back to 0" severity error;

        report "tb_pc_reg finished";
        done <= true;
        wait;
    end process;

end test;
