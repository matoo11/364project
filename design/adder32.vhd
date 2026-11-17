-- adder32.vhd
-- 32-bit adder. One computes PC + 4, another computes the branch target PC + imm.
-- No carry out: addresses just wrap around like in real hardware.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder32 is
    port (
        a   : in  std_logic_vector(31 downto 0);
        b   : in  std_logic_vector(31 downto 0);
        sum : out std_logic_vector(31 downto 0)
    );
end adder32;

architecture behavior of adder32 is
begin
    sum <= std_logic_vector(unsigned(a) + unsigned(b));
end behavior;
