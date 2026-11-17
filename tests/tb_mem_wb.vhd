-- tb_mem_wb.vhd
-- Checks that MEM/WB clears on reset (RegWrite = 0, so nothing is written)
-- and passes its fields on the rising edge.

library ieee;
use ieee.std_logic_1164.all;

entity tb_mem_wb is
end tb_mem_wb;

architecture test of tb_mem_wb is

    component mem_wb
        port (
            clk, reset : in std_logic;
            reg_write_in  : in std_logic;
            mem_to_reg_in : in std_logic_vector(1 downto 0);
            mem_data_in, alu_result_in  : in std_logic_vector(63 downto 0);
            rd_in : in std_logic_vector(4 downto 0);
            pc4_in : in std_logic_vector(63 downto 0);
            reg_write_out  : out std_logic;
            mem_to_reg_out : out std_logic_vector(1 downto 0);
            mem_data_out, alu_result_out  : out std_logic_vector(63 downto 0);
            rd_out : out std_logic_vector(4 downto 0);
            pc4_out : out std_logic_vector(63 downto 0)
        );
    end component;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean := false;

    -- an ld x4 that loaded 12
    signal reg_write_in  : std_logic := '1';
    signal mem_to_reg_in : std_logic_vector(1 downto 0) := "01";   -- 01 = loaded value
    signal mem_data_in   : std_logic_vector(63 downto 0) := x"000000000000000C";
    signal alu_result_in : std_logic_vector(63 downto 0) := x"0000000000000010";
    signal rd_in         : std_logic_vector(4 downto 0) := "00100";

    signal reg_write_out  : std_logic;
    signal mem_to_reg_out : std_logic_vector(1 downto 0);
    signal pc4_out        : std_logic_vector(63 downto 0);
    signal mem_data_out, alu_result_out  : std_logic_vector(63 downto 0);
    signal rd_out : std_logic_vector(4 downto 0);

begin

    uut: mem_wb port map (
        clk => clk, reset => reset,
        reg_write_in => reg_write_in, mem_to_reg_in => mem_to_reg_in,
        mem_data_in => mem_data_in, alu_result_in => alu_result_in, rd_in => rd_in,
        pc4_in => x"0000000000000010",
        reg_write_out => reg_write_out, mem_to_reg_out => mem_to_reg_out,
        mem_data_out => mem_data_out, alu_result_out => alu_result_out, rd_out => rd_out,
        pc4_out => pc4_out
    );

    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        wait until rising_edge(clk);
        wait for 1 ns;
        assert reg_write_out = '0' and rd_out = "00000"
            report "reset should clear MEM/WB" severity error;

        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert reg_write_out = '1' and mem_to_reg_out = "01" report "WB control not passed" severity error;
        assert pc4_out = x"0000000000000010" report "PC + 4 not passed" severity error;
        assert mem_data_out = x"000000000000000C" report "loaded value not passed" severity error;
        assert alu_result_out = x"0000000000000010" report "ALU result not passed" severity error;
        assert rd_out = "00100" report "rd not passed" severity error;

        report "tb_mem_wb finished";
        done <= true;
        wait;
    end process;

end test;
