-- tb_id_ex.vhd
-- Checks that ID/EX clears on reset (all control signals 0)
-- and passes every field through on the rising edge.

library ieee;
use ieee.std_logic_1164.all;

entity tb_id_ex is
end tb_id_ex;

architecture test of tb_id_ex is

    component id_ex
        port (
            clk, reset : in std_logic;
            reg_write_in  : in std_logic;
            mem_to_reg_in : in std_logic_vector(1 downto 0);
            mem_read_in, mem_write_in, branch_in, jump_in : in std_logic;
            alu_src_in : in std_logic;
            alu_op_in  : in std_logic_vector(1 downto 0);
            lui_in     : in std_logic;
            pc_in, rd1_in, rd2_in, imm_in : in std_logic_vector(63 downto 0);
            funct3_in   : in std_logic_vector(2 downto 0);
            funct7b5_in : in std_logic;
            rd_in       : in std_logic_vector(4 downto 0);
            reg_write_out  : out std_logic;
            mem_to_reg_out : out std_logic_vector(1 downto 0);
            mem_read_out, mem_write_out, branch_out, jump_out : out std_logic;
            alu_src_out : out std_logic;
            alu_op_out  : out std_logic_vector(1 downto 0);
            lui_out     : out std_logic;
            pc_out, rd1_out, rd2_out, imm_out : out std_logic_vector(63 downto 0);
            funct3_out   : out std_logic_vector(2 downto 0);
            funct7b5_out : out std_logic;
            rd_out       : out std_logic_vector(4 downto 0)
        );
    end component;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean := false;

    -- inputs: an ld x6, -16(x7) in ID
    signal ctrl_in  : std_logic_vector(8 downto 0) := "101100100";  -- RegWrite MemtoReg(2) MemRead MemWrite Branch ALUSrc ALUOp(2)
    signal pc_in    : std_logic_vector(63 downto 0) := x"0000000000000020";
    signal rd1_in   : std_logic_vector(63 downto 0) := x"0000000000000018";
    signal rd2_in   : std_logic_vector(63 downto 0) := x"0000000000000000";
    signal imm_in   : std_logic_vector(63 downto 0) := x"FFFFFFFFFFFFFFF0";
    signal funct3_in : std_logic_vector(2 downto 0) := "011";
    signal rd_in    : std_logic_vector(4 downto 0) := "00110";

    signal ctrl_out : std_logic_vector(8 downto 0);
    signal pc_out, rd1_out, rd2_out, imm_out : std_logic_vector(63 downto 0);
    signal funct3_out : std_logic_vector(2 downto 0);
    signal funct7b5_out : std_logic;
    signal rd_out   : std_logic_vector(4 downto 0);
    signal lui_out  : std_logic;
    signal jump_out : std_logic;

begin

    uut: id_ex port map (
        clk => clk, reset => reset,
        reg_write_in => ctrl_in(8), mem_to_reg_in => ctrl_in(7 downto 6),
        mem_read_in => ctrl_in(5), mem_write_in => ctrl_in(4), branch_in => ctrl_in(3), jump_in => '1',
        alu_src_in => ctrl_in(2), alu_op_in => ctrl_in(1 downto 0), lui_in => '1',
        pc_in => pc_in, rd1_in => rd1_in, rd2_in => rd2_in, imm_in => imm_in,
        funct3_in => funct3_in, funct7b5_in => '0', rd_in => rd_in,
        reg_write_out => ctrl_out(8), mem_to_reg_out => ctrl_out(7 downto 6),
        mem_read_out => ctrl_out(5), mem_write_out => ctrl_out(4), branch_out => ctrl_out(3),
        jump_out => jump_out,
        alu_src_out => ctrl_out(2), alu_op_out => ctrl_out(1 downto 0), lui_out => lui_out,
        pc_out => pc_out, rd1_out => rd1_out, rd2_out => rd2_out, imm_out => imm_out,
        funct3_out => funct3_out, funct7b5_out => funct7b5_out, rd_out => rd_out
    );

    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        wait until rising_edge(clk);
        wait for 1 ns;
        assert ctrl_out = "000000000" and rd_out = "00000" and lui_out = '0'
            report "reset should clear the control signals" severity error;

        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert ctrl_out = "101100100" report "control signals not passed" severity error;
        assert pc_out = x"0000000000000020" report "PC not passed" severity error;
        assert rd1_out = x"0000000000000018" report "rd1 not passed" severity error;
        assert imm_out = x"FFFFFFFFFFFFFFF0" report "imm not passed" severity error;
        assert funct3_out = "011" report "funct3 not passed" severity error;
        assert rd_out = "00110" report "rd not passed" severity error;
        assert lui_out = '1' report "lui not passed" severity error;
        assert jump_out = '1' report "jump not passed" severity error;

        -- a different instruction arrives: the old one stays until the edge
        ctrl_in <= "000001001";   -- beq
        rd_in   <= "00000";
        wait for 2 ns;
        assert ctrl_out = "101100100" report "ID/EX changed before the edge" severity error;
        wait until rising_edge(clk);
        wait for 1 ns;
        assert ctrl_out = "000001001" report "second instruction not passed" severity error;

        report "tb_id_ex finished";
        done <= true;
        wait;
    end process;

end test;
