-- data_mem.vhd
-- Data memory: 64 doublewords of 64 bits (512 bytes).
-- ld / sd use byte addresses that are multiples of 8, so the doubleword
-- number is the address without its 3 lowest bits.
--
-- Writing happens on the rising clock edge when MemWrite = 1.
-- Reading is combinational and only gives data when MemRead = 1.
--
-- funct3 says how much to read or write: 011 = a doubleword (ld / sd),
-- 000 = one byte (lb / sb). The byte is chosen by the 3 lowest address bits;
-- lb sign-extends it, sb changes only that byte and leaves the other 7 alone.
-- (funct3 defaults to 011, so it can be left unconnected for ld/sd only.)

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
        funct3    : in  std_logic_vector(2 downto 0) := "011";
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
    signal byte_n : integer range 0 to 7;   -- which byte of the doubleword

begin

    index  <= to_integer(unsigned(addr(8 downto 3)));
    byte_n <= to_integer(unsigned(addr(2 downto 0)));

    process (clk)
    begin
        if rising_edge(clk) then
            if mem_write = '1' then
                if funct3 = "000" then
                    -- sb: write the low byte of wd into byte number byte_n
                    for i in 0 to 7 loop
                        if byte_n = i then
                            ram(index)(8 * i + 7 downto 8 * i) <= wd(7 downto 0);
                        end if;
                    end loop;
                else
                    ram(index) <= wd;   -- sd
                end if;
            end if;
        end if;
    end process;

    process (ram, index, byte_n, mem_read, funct3)
        variable dw : std_logic_vector(63 downto 0);
        variable b  : std_logic_vector(7 downto 0);
        variable s  : std_logic_vector(55 downto 0);   -- copies of the byte's sign bit
    begin
        dw := ram(index);
        b  := dw(7 downto 0);
        for i in 0 to 7 loop
            if byte_n = i then
                b := dw(8 * i + 7 downto 8 * i);
            end if;
        end loop;

        if mem_read = '0' then
            rd <= (others => '0');
        elsif funct3 = "000" then
            s  := (others => b(7));
            rd <= s & b;                      -- lb: sign-extend the byte
        else
            rd <= dw;                         -- ld
        end if;
    end process;

end behavior;
