-- mux2.vhd
-- 2-to-1 multiplexer, 64 bits wide.
-- Used for ALUSrc (register or immediate) and PCSrc (PC+4 or branch target).

library ieee;
use ieee.std_logic_1164.all;

entity mux2 is
    port (
        a   : in  std_logic_vector(63 downto 0);   -- chosen when sel = 0
        b   : in  std_logic_vector(63 downto 0);   -- chosen when sel = 1
        sel : in  std_logic;
        y   : out std_logic_vector(63 downto 0) := (others => '0')
    );
end mux2;

architecture behavior of mux2 is
begin
    y <= a when sel = '0' else b;
end behavior;
