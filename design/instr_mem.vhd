-- instr_mem.vhd
-- Instruction memory (read only). 64 instructions of 32 bits.
-- The PC is a byte address and every instruction is 4 bytes,
-- so the word number is the PC without its 2 lowest bits.
--
-- The generic PROG picks which test program is loaded (see programs_pkg.vhd).

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.programs_pkg.all;

entity instr_mem is
    generic (
        PROG : integer := 0
    );
    port (
        addr  : in  std_logic_vector(63 downto 0);   -- the PC
        instr : out std_logic_vector(31 downto 0) := (others => '0')
    );
end instr_mem;

architecture behavior of instr_mem is
    constant rom : rom_type := program(PROG);
begin
    instr <= rom(to_integer(unsigned(addr(7 downto 2))));
end behavior;
