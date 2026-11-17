-- instr_mem.vhd
-- Instruction memory (read only). 64 instructions of 32 bits.
-- The PC is a byte address and every instruction is 4 bytes,
-- so the word number is the PC without its 2 lowest bits.
--
-- The program below is the test program. To run another one, assemble it in RARS
-- and replace the words in the table.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instr_mem is
    port (
        addr  : in  std_logic_vector(63 downto 0);   -- the PC
        instr : out std_logic_vector(31 downto 0)
    );
end instr_mem;

architecture behavior of instr_mem is

    type rom_type is array (0 to 63) of std_logic_vector(31 downto 0);

    constant NOP : std_logic_vector(31 downto 0) := x"00000013";   -- addi x0, x0, 0

    constant rom : rom_type := (
        0      => x"00003083",   -- ld  x1, 0(x0)
        1      => x"00803103",   -- ld  x2, 8(x0)
        2      => x"002081B3",   -- add x3, x1, x2
        3      => x"00303823",   -- sd  x3, 16(x0)
        others => NOP
    );

begin
    instr <= rom(to_integer(unsigned(addr(7 downto 2))));
end behavior;
