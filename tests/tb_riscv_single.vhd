-- tb_riscv_single.vhd
-- Runs the test programs on the single-cycle processor and checks the registers
-- at the end against the values worked out by hand (written at the top of each .s file).
-- Each program gets its own copy of the processor, and they all run at the same time.
--
--   cpu1  p1_alu.s     add, sub, and, or
--   cpu2  p2_mem.s     ld, sd (the stored values are loaded back to check memory)
--   cpu3  p3_branch.s  beq taken, not taken, and a loop going backwards

library ieee;
use ieee.std_logic_1164.all;

entity tb_riscv_single is
end tb_riscv_single;

architecture test of tb_riscv_single is

    component riscv_single
        generic (PROG : integer);
        port (
            clk, reset : in  std_logic;
            pc_out     : out std_logic_vector(63 downto 0);
            instr_out  : out std_logic_vector(31 downto 0);
            dbg_reg    : in  std_logic_vector(4 downto 0);
            dbg_val    : out std_logic_vector(63 downto 0)
        );
    end component;

    type pc_array    is array (1 to 3) of std_logic_vector(63 downto 0);
    type instr_array is array (1 to 3) of std_logic_vector(31 downto 0);

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean := false;

    signal pc    : pc_array;
    signal instr : instr_array;
    signal dbg_reg1, dbg_reg2, dbg_reg3 : std_logic_vector(4 downto 0) := "00000";
    signal dbg_val1, dbg_val2, dbg_val3 : std_logic_vector(63 downto 0);

begin

    cpu1: riscv_single generic map (PROG => 1)
        port map (clk => clk, reset => reset, pc_out => pc(1), instr_out => instr(1),
                  dbg_reg => dbg_reg1, dbg_val => dbg_val1);

    cpu2: riscv_single generic map (PROG => 2)
        port map (clk => clk, reset => reset, pc_out => pc(2), instr_out => instr(2),
                  dbg_reg => dbg_reg2, dbg_val => dbg_val2);

    cpu3: riscv_single generic map (PROG => 3)
        port map (clk => clk, reset => reset, pc_out => pc(3), instr_out => instr(3),
                  dbg_reg => dbg_reg3, dbg_val => dbg_val3);

    clk <= not clk after 5 ns when not done else '0';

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

        -- one instruction per cycle; 30 cycles is more than any program needs
        for i in 1 to 30 loop
            wait until rising_edge(clk);
        end loop;
        wait for 1 ns;

        -- p1_alu.s
        check(dbg_reg1, dbg_val1, "00001", x"0000000000000005", "p1: x1");
        check(dbg_reg1, dbg_val1, "00010", x"0000000000000007", "p1: x2");
        check(dbg_reg1, dbg_val1, "00011", x"000000000000000C", "p1: x3 = x1 + x2");
        check(dbg_reg1, dbg_val1, "00100", x"FFFFFFFFFFFFFFFE", "p1: x4 = x1 - x2");
        check(dbg_reg1, dbg_val1, "00101", x"0000000000000005", "p1: x5 = x1 and x2");
        check(dbg_reg1, dbg_val1, "00110", x"0000000000000007", "p1: x6 = x1 or x2");
        check(dbg_reg1, dbg_val1, "00111", x"0000000000000002", "p1: x7 = x2 - x1");

        -- p2_mem.s
        check(dbg_reg2, dbg_val2, "00011", x"000000000000000C", "p2: x3 = 12");
        check(dbg_reg2, dbg_val2, "00100", x"000000000000000C", "p2: x4 loaded from 16");
        check(dbg_reg2, dbg_val2, "00101", x"0000000000000005", "p2: x5 loaded from 24");
        check(dbg_reg2, dbg_val2, "00111", x"0000000000000018", "p2: x7 = 24");
        check(dbg_reg2, dbg_val2, "00110", x"0000000000000007", "p2: x6 loaded from -16(x7)");

        -- p3_branch.s (17 instructions run, then it waits in "done")
        check(dbg_reg3, dbg_val3, "00011", x"000000000000000C", "p3: x3 (beq not taken)");
        check(dbg_reg3, dbg_val3, "00100", x"0000000000000000", "p3: x4 should be skipped");
        check(dbg_reg3, dbg_val3, "00101", x"000000000000000E", "p3: x5 = 14");
        check(dbg_reg3, dbg_val3, "00110", x"000000000000000F", "p3: x6 after the loop");
        check(dbg_reg3, dbg_val3, "01001", x"000000000000000F", "p3: x9 = x6");
        assert pc(3) = x"0000000000000030" report "p3: PC should stay at done (0x30)" severity error;

        report "tb_riscv_single finished";
        done <= true;
        wait;
    end process;

end test;
