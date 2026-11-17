-- adder64.vhd
-- 64-bit adder. One computes PC + 4, another computes the branch target PC + imm.
-- No carry out: addresses just wrap around like in real hardware.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder64 is
    port (
        a   : in  std_logic_vector(63 downto 0);
        b   : in  std_logic_vector(63 downto 0);
        sum : out std_logic_vector(63 downto 0)
    );
end adder64;

architecture behavior of adder64 is
begin
    sum <= std_logic_vector(unsigned(a) + unsigned(b));
end behavior;
