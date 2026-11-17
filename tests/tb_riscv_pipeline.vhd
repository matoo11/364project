-- tb_riscv_pipeline.vhd
-- Runs the test programs (the versions with nops) on the pipelined processor and checks
-- the registers at the end against the values worked out by hand.
-- Each program gets its own copy of the processor, and they all run at the same time.
--
--   cpu1  p1_alu_pipe.s     add, sub, and, or
--   cpu2  p2_mem_pipe.s     ld, sd
--   cpu3  p3_branch_pipe.s  beq taken, not taken, loop
--   cpu4  p_addi.s          addi (bonus)
--   cpu5  p_lui.s           lui (bonus)
--   cpu6  p_bne.s           bne (bonus)
--   cpu7  p_slt.s           slt (bonus)
--   cpu8  p_lb_sb.s         lb, sb (bonus)
--   cpu9  p_jal.s           jal (bonus)
--   cpu10  p_final.s         every instruction together
--
-- The trace process prints which instruction of cpu1 is in each stage every cycle
-- (the picture of 5 instructions in the pipeline at the same time).

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_riscv_pipeline is
end tb_riscv_pipeline;

architecture test of tb_riscv_pipeline is

    component riscv_pipeline
        generic (PROG : integer);
        port (
            clk, reset : in  std_logic;
            pc_out     : out std_logic_vector(63 downto 0);
            instr_out  : out std_logic_vector(31 downto 0);
            dbg_reg    : in  std_logic_vector(4 downto 0);
            dbg_val    : out std_logic_vector(63 downto 0)
        );
    end component;

    type pc_array    is array (1 to 10) of std_logic_vector(63 downto 0);
    type instr_array is array (1 to 10) of std_logic_vector(31 downto 0);

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean := false;

    signal pc    : pc_array;
    signal instr : instr_array;
    signal dbg_reg1, dbg_reg2, dbg_reg3, dbg_reg4, dbg_reg5, dbg_reg6, dbg_reg7, dbg_reg8, dbg_reg9, dbg_reg10 : std_logic_vector(4 downto 0) := "00000";
    signal dbg_val1, dbg_val2, dbg_val3, dbg_val4, dbg_val5, dbg_val6, dbg_val7, dbg_val8, dbg_val9, dbg_val10 : std_logic_vector(63 downto 0);

begin

    cpu1: riscv_pipeline generic map (PROG => 4)
        port map (clk => clk, reset => reset, pc_out => pc(1), instr_out => instr(1),
                  dbg_reg => dbg_reg1, dbg_val => dbg_val1);

    cpu2: riscv_pipeline generic map (PROG => 5)
        port map (clk => clk, reset => reset, pc_out => pc(2), instr_out => instr(2),
                  dbg_reg => dbg_reg2, dbg_val => dbg_val2);

    cpu3: riscv_pipeline generic map (PROG => 6)
        port map (clk => clk, reset => reset, pc_out => pc(3), instr_out => instr(3),
                  dbg_reg => dbg_reg3, dbg_val => dbg_val3);

    cpu4: riscv_pipeline generic map (PROG => 7)
        port map (clk => clk, reset => reset, pc_out => pc(4), instr_out => instr(4),
                  dbg_reg => dbg_reg4, dbg_val => dbg_val4);

    cpu5: riscv_pipeline generic map (PROG => 8)
        port map (clk => clk, reset => reset, pc_out => pc(5), instr_out => instr(5),
                  dbg_reg => dbg_reg5, dbg_val => dbg_val5);

    cpu6: riscv_pipeline generic map (PROG => 9)
        port map (clk => clk, reset => reset, pc_out => pc(6), instr_out => instr(6),
                  dbg_reg => dbg_reg6, dbg_val => dbg_val6);

    cpu7: riscv_pipeline generic map (PROG => 10)
        port map (clk => clk, reset => reset, pc_out => pc(7), instr_out => instr(7),
                  dbg_reg => dbg_reg7, dbg_val => dbg_val7);

    cpu8: riscv_pipeline generic map (PROG => 11)
        port map (clk => clk, reset => reset, pc_out => pc(8), instr_out => instr(8),
                  dbg_reg => dbg_reg8, dbg_val => dbg_val8);

    cpu9: riscv_pipeline generic map (PROG => 12)
        port map (clk => clk, reset => reset, pc_out => pc(9), instr_out => instr(9),
                  dbg_reg => dbg_reg9, dbg_val => dbg_val9);

    cpu10: riscv_pipeline generic map (PROG => 13)
        port map (clk => clk, reset => reset, pc_out => pc(10), instr_out => instr(10),
                  dbg_reg => dbg_reg10, dbg_val => dbg_val10);

    clk <= not clk after 5 ns when not done else '0';

    -- There are no stalls, so an instruction simply moves one stage per clock:
    -- what was in IF last cycle is in ID now, and so on.
    trace: process

        -- 32 bits as 8 hex digits
        function hex (v : std_logic_vector(31 downto 0)) return string is
            constant digits : string(1 to 16) := "0123456789ABCDEF";
            variable s : string(1 to 8);
        begin
            for i in 0 to 7 loop
                s(8 - i) := digits(to_integer(unsigned(v(4 * i + 3 downto 4 * i))) + 1);
            end loop;
            return s;
        end function;

        type stages is array (1 to 5) of std_logic_vector(31 downto 0);   -- IF ID EX MEM WB
        variable st    : stages := (others => (others => '0'));
        variable cycle : integer := 0;

    begin
        wait until reset = '0';
        while cycle < 14 loop
            -- look in the middle of the cycle, when the instruction in IF is stable
            wait until falling_edge(clk);
            st := instr(1) & st(1 to 4);   -- shift everything one stage on
            report "cycle " & integer'image(cycle) &
                   "   IF " & hex(st(1)) & "   ID " & hex(st(2)) & "   EX " & hex(st(3)) &
                   "   MEM " & hex(st(4)) & "   WB " & hex(st(5));
            cycle := cycle + 1;
        end loop;
        wait;
    end process;

    process

        -- put register number n on a debug port and compare the value with what we expect
        procedure check (signal sel : out std_logic_vector(4 downto 0);
                         signal val : in  std_logic_vector(63 downto 0);
                         n          : in  std_logic_vector(4 downto 0);
                         expected   : in  std_logic_vector(63 downto 0);
                         name       : in  string) is
        begin
            sel <= n;
            wait for 1 ns;
            assert val = expected report name & " is wrong" severity error;
        end procedure;

    begin
        -- hold reset for one clock edge so the PC starts at 0
        wait until rising_edge(clk);
        wait for 1 ns;
        reset <= '0';

        -- the longest program (p_final) needs about 75 cycles to finish
        for i in 1 to 120 loop
            wait until rising_edge(clk);
        end loop;
        wait for 1 ns;

        -- p1_alu_pipe.s
        check(dbg_reg1, dbg_val1, "00001", x"0000000000000005", "p1_alu_pipe: x1");
        check(dbg_reg1, dbg_val1, "00010", x"0000000000000007", "p1_alu_pipe: x2");
        check(dbg_reg1, dbg_val1, "00011", x"000000000000000C", "p1_alu_pipe: x3 = x1 + x2");
        check(dbg_reg1, dbg_val1, "00100", x"FFFFFFFFFFFFFFFE", "p1_alu_pipe: x4 = x1 - x2");
        check(dbg_reg1, dbg_val1, "00101", x"0000000000000005", "p1_alu_pipe: x5 = x1 and x2");
        check(dbg_reg1, dbg_val1, "00110", x"0000000000000007", "p1_alu_pipe: x6 = x1 or x2");
        check(dbg_reg1, dbg_val1, "00111", x"0000000000000002", "p1_alu_pipe: x7 = x2 - x1");

        -- p2_mem_pipe.s
        check(dbg_reg2, dbg_val2, "00011", x"000000000000000C", "p2_mem_pipe: x3 = 12");
        check(dbg_reg2, dbg_val2, "00100", x"000000000000000C", "p2_mem_pipe: x4 loaded from 16");
        check(dbg_reg2, dbg_val2, "00101", x"0000000000000005", "p2_mem_pipe: x5 loaded from 24");
        check(dbg_reg2, dbg_val2, "00111", x"0000000000000018", "p2_mem_pipe: x7 = 24");
        check(dbg_reg2, dbg_val2, "00110", x"0000000000000007", "p2_mem_pipe: x6 loaded from -16(x7)");

        -- p3_branch_pipe.s
        check(dbg_reg3, dbg_val3, "00011", x"000000000000000C", "p3_branch_pipe: x3 (beq not taken)");
        check(dbg_reg3, dbg_val3, "00100", x"0000000000000000", "p3_branch_pipe: x4 should be skipped");
        check(dbg_reg3, dbg_val3, "00101", x"000000000000000E", "p3_branch_pipe: x5 = 14");
        check(dbg_reg3, dbg_val3, "00110", x"000000000000000F", "p3_branch_pipe: x6 after the loop");
        check(dbg_reg3, dbg_val3, "01001", x"000000000000000F", "p3_branch_pipe: x9 = x6");

        -- p_addi.s
        check(dbg_reg4, dbg_val4, "00001", x"000000000000000A", "p_addi: x1 = 10");
        check(dbg_reg4, dbg_val4, "00010", x"FFFFFFFFFFFFFFFD", "p_addi: x2 = -3");
        check(dbg_reg4, dbg_val4, "00011", x"0000000000000007", "p_addi: x3 = x1 - 3");
        check(dbg_reg4, dbg_val4, "00100", x"0000000000000007", "p_addi: x4 = x1 + x2");
        check(dbg_reg4, dbg_val4, "00101", x"0000000000000809", "p_addi: x5 = x1 + 2047");
        check(dbg_reg4, dbg_val4, "00000", x"0000000000000000", "p_addi: x0 stays 0");

        -- p_lui.s
        check(dbg_reg5, dbg_val5, "00001", x"0000000012345000", "p_lui: x1 = 0x12345000");
        check(dbg_reg5, dbg_val5, "00010", x"FFFFFFFFFFFFF000", "p_lui: x2 = 0xFFFFFFFFFFFFF000");
        check(dbg_reg5, dbg_val5, "00011", x"0000000012345678", "p_lui: x3 = 0x12345678");
        check(dbg_reg5, dbg_val5, "00100", x"0000000012344000", "p_lui: x4 = x1 + x2");

        -- p_bne.s
        check(dbg_reg6, dbg_val6, "00001", x"0000000000000000", "p_bne: x1 counted down to 0");
        check(dbg_reg6, dbg_val6, "00010", x"0000000000000006", "p_bne: x2 = 3 + 2 + 1");
        check(dbg_reg6, dbg_val6, "00011", x"0000000000000001", "p_bne: x3 after the loop");
        check(dbg_reg6, dbg_val6, "00100", x"0000000000000007", "p_bne: x4 (bne not taken)");
        check(dbg_reg6, dbg_val6, "00101", x"0000000000000000", "p_bne: x5 should never be written");

        -- p_slt.s
        check(dbg_reg7, dbg_val7, "00100", x"0000000000000001", "p_slt: x4 = (3 < 5)");
        check(dbg_reg7, dbg_val7, "00101", x"0000000000000000", "p_slt: x5 = (5 < 3)");
        check(dbg_reg7, dbg_val7, "00110", x"0000000000000000", "p_slt: x6 = (3 < 3)");
        check(dbg_reg7, dbg_val7, "00111", x"0000000000000001", "p_slt: x7 = (-1 < 3) signed");
        check(dbg_reg7, dbg_val7, "01000", x"0000000000000000", "p_slt: x8 = (3 < -1)");

        -- p_lb_sb.s
        check(dbg_reg8, dbg_val8, "00011", x"FFFFFFFFFFFFFFFE", "p_lb_sb: x3 = lb 0xFE sign-extended");
        check(dbg_reg8, dbg_val8, "00100", x"0000000000000041", "p_lb_sb: x4 = lb 0x41");
        check(dbg_reg8, dbg_val8, "00101", x"000000000041FE00", "p_lb_sb: x5 = ld after two sb");
        check(dbg_reg8, dbg_val8, "00110", x"0000000000000005", "p_lb_sb: x6 = lb of address 0");

        -- p_jal.s
        check(dbg_reg9, dbg_val9, "00001", x"0000000000000008", "p_jal: x1 = return address 8");
        check(dbg_reg9, dbg_val9, "00101", x"0000000000000001", "p_jal: x5 = 1");
        check(dbg_reg9, dbg_val9, "00110", x"0000000000000000", "p_jal: x6 should be jumped over");
        check(dbg_reg9, dbg_val9, "00111", x"0000000000000007", "p_jal: x7 = 7");
        check(dbg_reg9, dbg_val9, "01000", x"0000000000000000", "p_jal: x8 should be jumped over");
        check(dbg_reg9, dbg_val9, "01001", x"0000000000000009", "p_jal: x9 = x1 + x5");
        check(dbg_reg9, dbg_val9, "00000", x"0000000000000000", "p_jal: x0 stays 0");

        -- p_final.s
        check(dbg_reg10, dbg_val10, "00101", x"0000000000000018", "p_final: x5 = sum of the array");
        check(dbg_reg10, dbg_val10, "01011", x"0000000000000018", "p_final: x11 = sum loaded back");
        check(dbg_reg10, dbg_val10, "00110", x"0000000000000000", "p_final: x6 counter = 0");
        check(dbg_reg10, dbg_val10, "00111", x"0000000000000060", "p_final: x7 pointer = 96");
        check(dbg_reg10, dbg_val10, "01100", x"0000000000000001", "p_final: x12 = (9 < 24)");
        check(dbg_reg10, dbg_val10, "01101", x"000000000000000F", "p_final: x13 = 24 - 9");
        check(dbg_reg10, dbg_val10, "01110", x"0000000000000008", "p_final: x14 = 24 and 9");
        check(dbg_reg10, dbg_val10, "01111", x"0000000000000019", "p_final: x15 = 24 or 9");
        check(dbg_reg10, dbg_val10, "10000", x"0000000000001000", "p_final: x16 = lui 1");
        check(dbg_reg10, dbg_val10, "10010", x"FFFFFFFFFFFFFFAB", "p_final: x18 = lb 0xAB");
        check(dbg_reg10, dbg_val10, "10011", x"0000000000000000", "p_final: x19 skipped by beq");
        check(dbg_reg10, dbg_val10, "10101", x"0000000000000000", "p_final: x21 skipped by jal");
        check(dbg_reg10, dbg_val10, "10100", x"00000000000000A8", "p_final: x20 = return address of jal");

        report "tb_riscv_pipeline finished";
        done <= true;
        wait;
    end process;

end test;
