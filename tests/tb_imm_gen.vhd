-- tb_imm_gen.vhd
-- Feeds real instructions to the immediate generator and checks the immediate.

library ieee;
use ieee.std_logic_1164.all;

entity tb_imm_gen is
end tb_imm_gen;

architecture test of tb_imm_gen is

    component imm_gen
        port (
            instr : in  std_logic_vector(31 downto 0);
            imm   : out std_logic_vector(63 downto 0)
        );
    end component;

    signal instr : std_logic_vector(31 downto 0);
    signal imm   : std_logic_vector(63 downto 0);

begin

    uut: imm_gen port map (instr => instr, imm => imm);

    process
    begin
        -- I-type
        instr <= x"00813083";   -- ld x1, 8(x2)
        wait for 10 ns;
        assert imm = x"0000000000000008" report "ld +8 wrong" severity error;

        instr <= x"FF813083";   -- ld x1, -8(x2)
        wait for 10 ns;
        assert imm = x"FFFFFFFFFFFFFFF8" report "ld -8 wrong (sign extension)" severity error;

        instr <= x"FFF00293";   -- addi x5, x0, -1
        wait for 10 ns;
        assert imm = x"FFFFFFFFFFFFFFFF" report "addi -1 wrong" severity error;

        -- S-type: the immediate is split in two parts of the instruction
        instr <= x"00303823";   -- sd x3, 16(x0)
        wait for 10 ns;
        assert imm = x"0000000000000010" report "sd +16 wrong" severity error;

        instr <= x"FE313823";   -- sd x3, -16(x2)
        wait for 10 ns;
        assert imm = x"FFFFFFFFFFFFFFF0" report "sd -16 wrong" severity error;

        -- B-type: the output is offset / 2 (the datapath shifts it left 1)
        instr <= x"00208863";   -- beq x1, x2, +16
        wait for 10 ns;
        assert imm = x"0000000000000008" report "beq +16 should give 8" severity error;

        instr <= x"FE208CE3";   -- beq x1, x2, -8 (a loop going back)
        wait for 10 ns;
        assert imm = x"FFFFFFFFFFFFFFFC" report "beq -8 should give -4" severity error;

        -- U-type: the 20 bits go to the top of a 32-bit value, then sign-extended
        instr <= x"123450B7";   -- lui x1, 0x12345
        wait for 10 ns;
        assert imm = x"0000000012345000" report "lui 0x12345 wrong" severity error;

        instr <= x"FFFFF0B7";   -- lui x1, 0xFFFFF (negative)
        wait for 10 ns;
        assert imm = x"FFFFFFFFFFFFF000" report "lui 0xFFFFF wrong (sign extension)" severity error;

        -- J-type: offset / 2, like branches
        instr <= x"008000EF";   -- jal x1, +8
        wait for 10 ns;
        assert imm = x"0000000000000004" report "jal +8 should give 4" severity error;

        instr <= x"FF1FF06F";   -- jal x0, -16
        wait for 10 ns;
        assert imm = x"FFFFFFFFFFFFFFF8" report "jal -16 should give -8" severity error;

        instr <= x"001000EF";   -- jal x1, +2048 (uses the bit in instr(20))
        wait for 10 ns;
        assert imm = x"0000000000000400" report "jal +2048 should give 1024" severity error;

        -- R-type has no immediate
        instr <= x"002081B3";   -- add x3, x1, x2
        wait for 10 ns;
        assert imm = x"0000000000000000" report "R-type should give 0" severity error;

        report "tb_imm_gen finished";
        wait;
    end process;

end test;
