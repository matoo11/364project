-- tb_if_id.vhd
-- Checks that IF/ID clears on reset, takes its inputs on the rising edge
-- and keeps them until the next edge.

library ieee;
use ieee.std_logic_1164.all;

entity tb_if_id is
end tb_if_id;

architecture test of tb_if_id is

    component if_id
        port (
            clk, reset : in  std_logic;
            pc_in      : in  std_logic_vector(63 downto 0);
            instr_in   : in  std_logic_vector(31 downto 0);
            pc_out     : out std_logic_vector(63 downto 0);
            instr_out  : out std_logic_vector(31 downto 0)
        );
    end component;

    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal pc_in     : std_logic_vector(63 downto 0) := x"0000000000000008";
    signal instr_in  : std_logic_vector(31 downto 0) := x"002081B3";
    signal pc_out    : std_logic_vector(63 downto 0);
    signal instr_out : std_logic_vector(31 downto 0);
    signal done      : boolean := false;

begin

    uut: if_id port map (clk => clk, reset => reset, pc_in => pc_in, instr_in => instr_in,
                         pc_out => pc_out, instr_out => instr_out);

    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc_out = x"0000000000000000" and instr_out = x"00000000"
            report "reset should clear IF/ID" severity error;

        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc_out = x"0000000000000008" and instr_out = x"002081B3"
            report "IF/ID did not take its inputs" severity error;

        -- new inputs in the middle of the cycle must wait for the edge
        pc_in    <= x"000000000000000C";
        instr_in <= x"00303823";
        wait for 2 ns;
        assert instr_out = x"002081B3" report "IF/ID changed before the edge" severity error;

        wait until rising_edge(clk);
        wait for 1 ns;
        assert pc_out = x"000000000000000C" and instr_out = x"00303823"
            report "IF/ID did not take the second instruction" severity error;

        report "tb_if_id finished";
        done <= true;
        wait;
    end process;

end test;
