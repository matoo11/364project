-- tb_data_mem.vhd
-- Checks the starting values, a store followed by a load,
-- and that nothing is written while MemWrite = 0.

library ieee;
use ieee.std_logic_1164.all;

entity tb_data_mem is
end tb_data_mem;

architecture test of tb_data_mem is

    component data_mem
        port (
            clk                 : in  std_logic;
            addr, wd            : in  std_logic_vector(63 downto 0);
            mem_read, mem_write : in  std_logic;
            funct3              : in  std_logic_vector(2 downto 0);
            rd                  : out std_logic_vector(63 downto 0)
        );
    end component;

    signal clk       : std_logic := '0';
    signal addr, wd  : std_logic_vector(63 downto 0) := (others => '0');
    signal mem_read  : std_logic := '0';
    signal mem_write : std_logic := '0';
    signal funct3    : std_logic_vector(2 downto 0) := "011";   -- ld / sd
    signal rd        : std_logic_vector(63 downto 0);
    signal done      : boolean := false;

begin

    uut: data_mem port map (clk => clk, addr => addr, wd => wd,
                            mem_read => mem_read, mem_write => mem_write,
                            funct3 => funct3, rd => rd);

    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        -- starting values
        mem_read <= '1';
        addr <= x"0000000000000000";
        wait for 2 ns;
        assert rd = x"0000000000000005" report "address 0 should start as 5" severity error;

        addr <= x"0000000000000008";
        wait for 2 ns;
        assert rd = x"0000000000000007" report "address 8 should start as 7" severity error;

        -- MemRead = 0 gives zeros
        mem_read <= '0';
        wait for 2 ns;
        assert rd = x"0000000000000000" report "output should be 0 when MemRead=0" severity error;

        -- store 0x1234 at address 16
        addr <= x"0000000000000010";
        wd <= x"0000000000001234";
        mem_write <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        mem_write <= '0';

        mem_read <= '1';
        wait for 2 ns;
        assert rd = x"0000000000001234" report "load after store gave the wrong value" severity error;

        -- MemWrite = 0: a new wd must not be stored
        wd <= x"FFFFFFFFFFFFFFFF";
        wait until rising_edge(clk);
        wait for 1 ns;
        assert rd = x"0000000000001234" report "memory changed while MemWrite=0" severity error;

        -- the other addresses were not touched
        addr <= x"0000000000000000";
        wait for 2 ns;
        assert rd = x"0000000000000005" report "address 0 changed" severity error;

        -- lb: store 0x...80FF7F01 at address 32, then read single bytes
        funct3 <= "011";
        addr <= x"0000000000000020";
        wd <= x"1122334480FF7F01";
        mem_write <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        mem_write <= '0';

        funct3 <= "000";   -- lb
        addr <= x"0000000000000020";   -- byte 0 = 0x01
        wait for 2 ns;
        assert rd = x"0000000000000001" report "lb byte 0 wrong" severity error;

        addr <= x"0000000000000021";   -- byte 1 = 0x7F (positive)
        wait for 2 ns;
        assert rd = x"000000000000007F" report "lb byte 1 wrong" severity error;

        addr <= x"0000000000000022";   -- byte 2 = 0xFF (-1)
        wait for 2 ns;
        assert rd = x"FFFFFFFFFFFFFFFF" report "lb byte 2 should sign-extend to -1" severity error;

        addr <= x"0000000000000023";   -- byte 3 = 0x80 (-128)
        wait for 2 ns;
        assert rd = x"FFFFFFFFFFFFFF80" report "lb byte 3 should sign-extend to -128" severity error;

        addr <= x"0000000000000027";   -- byte 7 = 0x11
        wait for 2 ns;
        assert rd = x"0000000000000011" report "lb byte 7 wrong" severity error;

        -- sb: change byte 5 of address 32 to 0xAB, the rest must stay
        funct3 <= "000";
        addr <= x"0000000000000025";
        wd <= x"FFFFFFFFFFFFFFAB";   -- only the low byte is stored
        mem_write <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        mem_write <= '0';

        funct3 <= "011";   -- read the whole doubleword back
        addr <= x"0000000000000020";
        wait for 2 ns;
        assert rd = x"1122AB4480FF7F01" report "sb changed the wrong bytes" severity error;

        report "tb_data_mem finished";
        done <= true;
        wait;
    end process;

end test;
