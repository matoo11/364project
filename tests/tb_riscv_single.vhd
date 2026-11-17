-- tb_riscv_single.vhd
-- Runs the test programs on the single-cycle processor and checks the registers
-- at the end against the values worked out by hand (written at the top of each .s file).
--
-- p1_alu.s : add, sub, and, or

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

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean := false;

    -- program 1
    signal pc1      : std_logic_vector(63 downto 0);
    signal instr1   : std_logic_vector(31 downto 0);
    signal dbg_reg1 : std_logic_vector(4 downto 0) := "00000";
    signal dbg_val1 : std_logic_vector(63 downto 0);

begin

    cpu1: riscv_single generic map (PROG => 1)
        port map (clk => clk, reset => reset, pc_out => pc1, instr_out => instr1,
                  dbg_reg => dbg_reg1, dbg_val => dbg_val1);

    clk <= not clk after 5 ns when not done else '0';

    process

        -- look at register n of cpu1 and compare it with what we expect
        procedure check1 (n : in std_logic_vector(4 downto 0);
                          expected : in std_logic_vector(63 downto 0);
                          name : in string) is
        begin
            dbg_reg1 <= n;
            wait for 1 ns;
            assert dbg_val1 = expected report "p1: " & name & " is wrong" severity error;
        end procedure;

    begin
        -- hold reset for one clock edge so the PC starts at 0
        wait until rising_edge(clk);
        wait for 1 ns;
        reset <= '0';

        -- 7 instructions, one per cycle, plus a few spare cycles
        for i in 1 to 10 loop
            wait until rising_edge(clk);
        end loop;
        wait for 1 ns;

        check1("00001", x"0000000000000005", "x1");
        check1("00010", x"0000000000000007", "x2");
        check1("00011", x"000000000000000C", "x3 = x1 + x2");
        check1("00100", x"FFFFFFFFFFFFFFFE", "x4 = x1 - x2");
        check1("00101", x"0000000000000005", "x5 = x1 and x2");
        check1("00110", x"0000000000000007", "x6 = x1 or x2");
        check1("00111", x"0000000000000002", "x7 = x2 - x1");

        report "tb_riscv_single finished";
        done <= true;
        wait;
    end process;

end test;
