-- riscv_pkg.vhd
-- Constants used by more than one file, so they are written only once.

library ieee;
use ieee.std_logic_1164.all;

package riscv_pkg is

    -- opcodes (instruction bits 6..0)
    constant OP_RTYPE  : std_logic_vector(6 downto 0) := "0110011";  -- add, sub, and, or, slt
    constant OP_ITYPE  : std_logic_vector(6 downto 0) := "0010011";  -- addi
    constant OP_LOAD   : std_logic_vector(6 downto 0) := "0000011";  -- lw, lb
    constant OP_STORE  : std_logic_vector(6 downto 0) := "0100011";  -- sw, sb
    constant OP_BRANCH : std_logic_vector(6 downto 0) := "1100011";  -- beq, bne
    constant OP_LUI    : std_logic_vector(6 downto 0) := "0110111";
    constant OP_JAL    : std_logic_vector(6 downto 0) := "1101111";

end riscv_pkg;
