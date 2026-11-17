-- mux3.vhd
-- 3-to-1 multiplexer, 32 bits wide.
-- Used in write-back to pick what goes into the register:
--   "00" ALU result, "01" data from memory, "10" PC+4 (the return address for jal)

library ieee;
use ieee.std_logic_1164.all;

entity mux3 is
    port (
        a   : in  std_logic_vector(31 downto 0);   -- sel = "00"
        b   : in  std_logic_vector(31 downto 0);   -- sel = "01"
        c   : in  std_logic_vector(31 downto 0);   -- sel = "10"
        sel : in  std_logic_vector(1 downto 0);
        y   : out std_logic_vector(31 downto 0)
    );
end mux3;

architecture behavior of mux3 is
begin
    with sel select
        y <= a when "00",
             b when "01",
             c when others;   -- "11" is never used, give c as well
end behavior;
