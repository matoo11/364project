-- programs_pkg.vhd
-- The machine code of the test programs (the .s files are in programs/).
-- The instruction memory has a generic PROG that picks one of them, so the
-- testbench can run any program without editing instr_mem.vhd.
--
--   0  small demo: ld, ld, add, sd (used by tb_instr_mem)
--   1  p1_alu.s
--   2  p2_mem.s
--   3  p3_branch.s
--   4  p1_alu_pipe.s     (the same programs with nops, for the pipeline)
--   5  p2_mem_pipe.s
--   6  p3_branch_pipe.s
--   7  p_addi.s
--   8  p_lui.s
--   9  p_bne.s
--   10 p_slt.s
--   11 p_lb_sb.s
--   12 p_jal.s
--   13 p_final.s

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
        7  => x"00000063",   -- done: beq x0, x0, done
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
        9  => x"00000063",   -- done: beq x0, x0, done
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

    constant P1_ALU_PIPE : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"002081B3",   -- add x3, x1, x2
        5  => x"40208233",   -- sub x4, x1, x2
        6  => x"0020F2B3",   -- and x5, x1, x2
        7  => x"0020E333",   -- or x6, x1, x2
        8  => x"401103B3",   -- sub x7, x2, x1
        9  => x"00000063",   -- done: beq x0, x0, done
        10 => x"00000013",   -- nop
        11 => x"00000013",   -- nop
        12 => x"00000013",   -- nop
        others => NOP
    );

    constant P2_MEM_PIPE : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"002081B3",   -- add x3, x1, x2
        5  => x"00000013",   -- nop
        6  => x"00000013",   -- nop
        7  => x"00303823",   -- sd x3, 16(x0)
        8  => x"01003203",   -- ld x4, 16(x0)
        9  => x"00103C23",   -- sd x1, 24(x0)
        10 => x"01803283",   -- ld x5, 24(x0)
        11 => x"003183B3",   -- add x7, x3, x3
        12 => x"00000013",   -- nop
        13 => x"00000013",   -- nop
        14 => x"FF03B303",   -- ld x6, -16(x7)
        15 => x"00000063",   -- done: beq x0, x0, done
        16 => x"00000013",   -- nop
        17 => x"00000013",   -- nop
        18 => x"00000013",   -- nop
        others => NOP
    );

    constant P3_BRANCH_PIPE : rom_type := (
        0  => x"00003083",   -- ld x1, 0(x0)
        1  => x"00803103",   -- ld x2, 8(x0)
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"00208A63",   -- beq x1, x2, skip1
        5  => x"00000013",   -- nop
        6  => x"00000013",   -- nop
        7  => x"00000013",   -- nop
        8  => x"002081B3",   -- add x3, x1, x2
        9  => x"00108A63",   -- beq x1, x1, skip2
        10 => x"00000013",   -- nop
        11 => x"00000013",   -- nop
        12 => x"00000013",   -- nop
        13 => x"00108233",   -- add x4, x1, x1
        14 => x"002102B3",   -- add x5, x2, x2
        15 => x"01003403",   -- ld x8, 16(x0)
        16 => x"00130333",   -- add x6, x6, x1
        17 => x"00000013",   -- nop
        18 => x"00000013",   -- nop
        19 => x"02830063",   -- beq x6, x8, out
        20 => x"00000013",   -- nop
        21 => x"00000013",   -- nop
        22 => x"00000013",   -- nop
        23 => x"FE0002E3",   -- beq x0, x0, loop
        24 => x"00000013",   -- nop
        25 => x"00000013",   -- nop
        26 => x"00000013",   -- nop
        27 => x"000304B3",   -- add x9, x6, x0
        28 => x"00000063",   -- beq x0, x0, done
        29 => x"00000013",   -- nop
        30 => x"00000013",   -- nop
        31 => x"00000013",   -- nop
        others => NOP
    );

    constant P_ADDI : rom_type := (
        0  => x"00A00093",   -- addi x1, x0, 10
        1  => x"FFD00113",   -- addi x2, x0, -3
        2  => x"06300013",   -- addi x0, x0, 99
        3  => x"00000013",   -- nop
        4  => x"FFD08193",   -- addi x3, x1, -3
        5  => x"00208233",   -- add x4, x1, x2
        6  => x"7FF08293",   -- addi x5, x1, 2047
        7  => x"00000063",   -- done: beq x0, x0, done
        8  => x"00000013",   -- nop
        9  => x"00000013",   -- nop
        10 => x"00000013",   -- nop
        others => NOP
    );

    constant P_LUI : rom_type := (
        0  => x"123450B7",   -- lui x1, 0x12345
        1  => x"FFFFF137",   -- lui x2, 0xFFFFF
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"67808193",   -- addi x3, x1, 0x678
        5  => x"00208233",   -- add x4, x1, x2
        6  => x"00000063",   -- done: beq x0, x0, done
        7  => x"00000013",   -- nop
        8  => x"00000013",   -- nop
        9  => x"00000013",   -- nop
        others => NOP
    );

    constant P_BNE : rom_type := (
        0  => x"00300093",   -- addi x1, x0, 3
        1  => x"00000113",   -- addi x2, x0, 0
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"00110133",   -- add x2, x2, x1
        5  => x"FFF08093",   -- addi x1, x1, -1
        6  => x"00000013",   -- nop
        7  => x"00000013",   -- nop
        8  => x"FE0098E3",   -- bne x1, x0, loop
        9  => x"00000013",   -- nop
        10 => x"00000013",   -- nop
        11 => x"00000013",   -- nop
        12 => x"00100193",   -- addi x3, x0, 1
        13 => x"02009263",   -- bne x1, x0, bad
        14 => x"00000013",   -- nop
        15 => x"00000013",   -- nop
        16 => x"00000013",   -- nop
        17 => x"00700213",   -- addi x4, x0, 7
        18 => x"00000063",   -- beq x0, x0, done
        19 => x"00000013",   -- nop
        20 => x"00000013",   -- nop
        21 => x"00000013",   -- nop
        22 => x"06300293",   -- addi x5, x0, 99
        others => NOP
    );

    constant P_SLT : rom_type := (
        0  => x"00300093",   -- addi x1, x0, 3
        1  => x"00500113",   -- addi x2, x0, 5
        2  => x"FFF00193",   -- addi x3, x0, -1
        3  => x"00000013",   -- nop
        4  => x"0020A233",   -- slt x4, x1, x2
        5  => x"001122B3",   -- slt x5, x2, x1
        6  => x"0010A333",   -- slt x6, x1, x1
        7  => x"0011A3B3",   -- slt x7, x3, x1
        8  => x"0030A433",   -- slt x8, x1, x3
        9  => x"00000063",   -- done: beq x0, x0, done
        10 => x"00000013",   -- nop
        11 => x"00000013",   -- nop
        12 => x"00000013",   -- nop
        others => NOP
    );

    constant P_LB_SB : rom_type := (
        0  => x"FFE00093",   -- addi x1, x0, -2
        1  => x"04100113",   -- addi x2, x0, 0x41
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"021000A3",   -- sb x1, 33(x0)
        5  => x"02200123",   -- sb x2, 34(x0)
        6  => x"02100183",   -- lb x3, 33(x0)
        7  => x"02200203",   -- lb x4, 34(x0)
        8  => x"02003283",   -- ld x5, 32(x0)
        9  => x"00000303",   -- lb x6, 0(x0)
        10 => x"00000063",   -- done: beq x0, x0, done
        11 => x"00000013",   -- nop
        12 => x"00000013",   -- nop
        13 => x"00000013",   -- nop
        others => NOP
    );

    constant P_JAL : rom_type := (
        0  => x"00100293",   -- addi x5, x0, 1
        1  => x"014000EF",   -- jal x1, target
        2  => x"00000013",   -- nop
        3  => x"00000013",   -- nop
        4  => x"00000013",   -- nop
        5  => x"06300313",   -- addi x6, x0, 99
        6  => x"00700393",   -- addi x7, x0, 7
        7  => x"0140006F",   -- jal x0, end
        8  => x"00000013",   -- nop
        9  => x"00000013",   -- nop
        10 => x"00000013",   -- nop
        11 => x"06300413",   -- addi x8, x0, 99
        12 => x"005084B3",   -- add x9, x1, x5
        13 => x"00000063",   -- beq x0, x0, done
        14 => x"00000013",   -- nop
        15 => x"00000013",   -- nop
        16 => x"00000013",   -- nop
        others => NOP
    );

    constant P_FINAL : rom_type := (
        0  => x"04000513",   -- addi x10, x0, 64
        1  => x"00300093",   -- addi x1, x0, 3
        2  => x"00500113",   -- addi x2, x0, 5
        3  => x"00700193",   -- addi x3, x0, 7
        4  => x"00153023",   -- sd x1, 0(x10)
        5  => x"00253423",   -- sd x2, 8(x10)
        6  => x"00353823",   -- sd x3, 16(x10)
        7  => x"00900213",   -- addi x4, x0, 9
        8  => x"00000013",   -- nop
        9  => x"00000013",   -- nop
        10 => x"00453C23",   -- sd x4, 24(x10)
        11 => x"00000293",   -- addi x5, x0, 0
        12 => x"00400313",   -- addi x6, x0, 4
        13 => x"00050393",   -- addi x7, x10, 0
        14 => x"00000013",   -- nop
        15 => x"00000013",   -- nop
        16 => x"0003B403",   -- ld x8, 0(x7)
        17 => x"FFF30313",   -- addi x6, x6, -1
        18 => x"00838393",   -- addi x7, x7, 8
        19 => x"008282B3",   -- add x5, x5, x8
        20 => x"FE0318E3",   -- bne x6, x0, loop
        21 => x"00000013",   -- nop
        22 => x"00000013",   -- nop
        23 => x"00000013",   -- nop
        24 => x"02553023",   -- sd x5, 32(x10)
        25 => x"02053583",   -- ld x11, 32(x10)
        26 => x"00522633",   -- slt x12, x4, x5
        27 => x"404286B3",   -- sub x13, x5, x4
        28 => x"0042F733",   -- and x14, x5, x4
        29 => x"0042E7B3",   -- or x15, x5, x4
        30 => x"00001837",   -- lui x16, 1
        31 => x"FAB00893",   -- addi x17, x0, -85
        32 => x"00000013",   -- nop
        33 => x"00000013",   -- nop
        34 => x"03150423",   -- sb x17, 40(x10)
        35 => x"02850903",   -- lb x18, 40(x10)
        36 => x"00558A63",   -- beq x11, x5, ok
        37 => x"00000013",   -- nop
        38 => x"00000013",   -- nop
        39 => x"00000013",   -- nop
        40 => x"06300993",   -- addi x19, x0, 99
        41 => x"01400A6F",   -- jal x20, end
        42 => x"00000013",   -- nop
        43 => x"00000013",   -- nop
        44 => x"00000013",   -- nop
        45 => x"06300A93",   -- addi x21, x0, 99
        46 => x"00000063",   -- beq x0, x0, end
        47 => x"00000013",   -- nop
        48 => x"00000013",   -- nop
        49 => x"00000013",   -- nop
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
            when 4      => return P1_ALU_PIPE;
            when 5      => return P2_MEM_PIPE;
            when 6      => return P3_BRANCH_PIPE;
            when 7      => return P_ADDI;
            when 8      => return P_LUI;
            when 9      => return P_BNE;
            when 10     => return P_SLT;
            when 11     => return P_LB_SB;
            when 12     => return P_JAL;
            when 13     => return P_FINAL;
            when others => return DEMO;
        end case;
    end program;

end programs_pkg;
