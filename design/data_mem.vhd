-- data_mem.vhd
-- Data memory: 64 doublewords of 64 bits (512 bytes).
-- ld / sd use byte addresses that are multiples of 8, so the doubleword
-- number is the address without its 3 lowest bits.
--
-- Writing happens on the rising clock edge when MemWrite = 1.
-- Reading is combinational and only gives data when MemRead = 1.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_mem is
    port (
        clk       : in  std_logic;
        addr      : in  std_logic_vector(63 downto 0);
        wd        : in  std_logic_vector(63 downto 0);   -- data to store
        mem_read  : in  std_logic;
        mem_write : in  std_logic;
        rd        : out std_logic_vector(63 downto 0)    -- data loaded
    );
end data_mem;

architecture behavior of data_mem is

    type ram_type is array (0 to 63) of std_logic_vector(63 downto 0);

    -- a few starting values so the test programs have something to load
    signal ram : ram_type := (
        0      => x"0000000000000005",   -- address 0
        1      => x"0000000000000007",   -- address 8
        2      => x"000000000000000F",   -- address 16 (15, the loop limit in p3_branch.s)
        others => (others => '0')
    );

    signal index : integer range 0 to 63;

begin

    index <= to_integer(unsigned(addr(8 downto 3)));

    process (clk)
    begin
        if rising_edge(clk) then
            if mem_write = '1' then
                ram(index) <= wd;
            end if;
        end if;
    end process;

    rd <= ram(index) when mem_read = '1' else (others => '0');

end behavior;
