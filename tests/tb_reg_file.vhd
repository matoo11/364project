-- tb_reg_file.vhd
-- Writes some registers and reads them back on both ports,
-- checks that x0 stays 0, and that nothing is written while RegWrite = 0.

library ieee;
use ieee.std_logic_1164.all;

entity tb_reg_file is
end tb_reg_file;

architecture test of tb_reg_file is

    component reg_file
        port (
            clk, reg_write : in  std_logic;
            rs1, rs2, rd   : in  std_logic_vector(4 downto 0);
            wd             : in  std_logic_vector(63 downto 0);
            rd1, rd2       : out std_logic_vector(63 downto 0);
            dbg_sel        : in  std_logic_vector(4 downto 0);
            dbg_val        : out std_logic_vector(63 downto 0)
        );
    end component;

    signal clk         : std_logic := '0';
    signal reg_write   : std_logic := '0';
    signal rs1, rs2, rd : std_logic_vector(4 downto 0) := "00000";
    signal wd          : std_logic_vector(63 downto 0) := (others => '0');
    signal rd1, rd2    : std_logic_vector(63 downto 0);
    signal dbg_sel     : std_logic_vector(4 downto 0) := "00000";
    signal dbg_val     : std_logic_vector(63 downto 0);
    signal done        : boolean := false;

begin

    uut: reg_file port map (clk => clk, reg_write => reg_write, rs1 => rs1, rs2 => rs2,
                            rd => rd, wd => wd, rd1 => rd1, rd2 => rd2,
                            dbg_sel => dbg_sel, dbg_val => dbg_val);

    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        -- x5 = 0x55
        reg_write <= '1';
        rd <= "00101";
        wd <= x"0000000000000055";
        wait until falling_edge(clk);
        wait for 1 ns;

        -- x10 = 0xAA
        rd <= "01010";
        wd <= x"00000000000000AA";
        wait until falling_edge(clk);
        wait for 1 ns;

        -- read both at the same time, on both ports
        reg_write <= '0';
        rs1 <= "00101";
        rs2 <= "01010";
        wait for 2 ns;
        assert rd1 = x"0000000000000055" report "x5 read wrong on port 1" severity error;
        assert rd2 = x"00000000000000AA" report "x10 read wrong on port 2" severity error;

        rs1 <= "01010";
        rs2 <= "00101";
        wait for 2 ns;
        assert rd1 = x"00000000000000AA" report "x10 read wrong on port 1" severity error;
        assert rd2 = x"0000000000000055" report "x5 read wrong on port 2" severity error;

        -- the debug port sees the same registers
        dbg_sel <= "01010";
        wait for 2 ns;
        assert dbg_val = x"00000000000000AA" report "x10 read wrong on the debug port" severity error;

        -- try to write x0
        reg_write <= '1';
        rd <= "00000";
        wd <= x"FFFFFFFFFFFFFFFF";
        wait until falling_edge(clk);
        wait for 1 ns;
        rs1 <= "00000";
        wait for 2 ns;
        assert rd1 = x"0000000000000000" report "x0 must stay 0" severity error;

        -- RegWrite = 0: x5 must keep its value
        reg_write <= '0';
        rd <= "00101";
        wd <= x"1111111111111111";
        wait until falling_edge(clk);
        wait for 1 ns;
        rs1 <= "00101";
        wait for 2 ns;
        assert rd1 = x"0000000000000055" report "x5 changed while RegWrite=0" severity error;

        -- write in the first half of the cycle, read in the second half
        wait until rising_edge(clk);
        reg_write <= '1';
        rd <= "00111";
        wd <= x"0000000000000077";
        rs2 <= "00111";
        wait until falling_edge(clk);
        wait for 1 ns;
        assert rd2 = x"0000000000000077" report "new x7 not readable in the same cycle" severity error;

        report "tb_reg_file finished";
        done <= true;
        wait;
    end process;

end test;
