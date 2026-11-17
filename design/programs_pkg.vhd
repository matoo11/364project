-- programs_pkg.vhd
-- The machine code of the test programs (the .s files are in programs/).
-- The instruction memory has a generic PROG that picks one of them, so the
-- testbench can run any program without editing instr_mem.vhd.
--
--   0  small demo: ld, ld, add, sd (used by tb_instr_mem)
--   1  p1_alu.s
--   2  p2_mem.s
--   3  p3_branch.s

library ieee;
use ieee.std_logic_1164.all;

package programs_pkg is

    type rom_type is array (0 to 63) of std_logic_vector(31 downto 0);

    constant NOP : std_logic_vector(31 downto 0) := x"00000013";   -- addi x0, x0, 0

    constant DEMO : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"002081B3",   -- add x3, x1, x2
        3  => x"00303823",   -- sd x3, 16(x0)
        others => NOP
    );

    constant P1_ALU : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"002081B3",   -- add x3, x1, x2
        3  => x"40208233",   -- sub x4, x1, x2
        4  => x"0020F2B3",   -- and x5, x1, x2
        5  => x"0020E333",   -- or x6, x1, x2
        6  => x"401103B3",   -- sub x7, x2, x1
        others => NOP
    );

    constant P2_MEM : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"002081B3",   -- add x3, x1, x2
        3  => x"00303823",   -- sd x3, 16(x0)
        4  => x"01003203",   -- ld x4, 16(x0)
        5  => x"00103C23",   -- sd x1, 24(x0)
        6  => x"01803283",   -- ld x5, 24(x0)
        7  => x"003183B3",   -- add x7, x3, x3
        8  => x"FF03B303",   -- ld x6, -16(x7)
        others => NOP
    );

    constant P3_BRANCH : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"00208463",   -- beq x1, x2, skip1
        3  => x"002081B3",   -- add x3, x1, x2
        4  => x"00108463",   -- skip1: beq x1, x1, skip2
        5  => x"00108233",   -- add x4, x1, x1
        6  => x"002102B3",   -- skip2: add x5, x2, x2
        7  => x"01003403",   -- ld x8, 16(x0)
        8  => x"00130333",   -- loop: add x6, x6, x1
        9  => x"00830463",   -- beq x6, x8, out
        10 => x"FE000CE3",   -- beq x0, x0, loop
        11 => x"000304B3",   -- out: add x9, x6, x0
        12 => x"00000063",   -- done: beq x0, x0, done
        others => NOP
    );

    function program (n : integer) return rom_type;

end programs_pkg;

package body programs_pkg is

    function program (n : integer) return rom_type is
    begin
        case n is
            when 1      => return P1_ALU;
            when 2      => return P2_MEM;
            when 3      => return P3_BRANCH;
            when others => return DEMO;
        end case;
    end program;

end programs_pkg;
