-- tb_ex_mem.vhd
-- Checks that EX/MEM clears on reset and passes its fields on the rising edge.

library ieee;
use ieee.std_logic_1164.all;

entity tb_ex_mem is
end tb_ex_mem;

architecture test of tb_ex_mem is

    component ex_mem
        port (
            clk, reset : in std_logic;
            reg_write_in  : in std_logic;
            mem_to_reg_in : in std_logic_vector(1 downto 0);
            mem_read_in, mem_write_in, branch_in, jump_in : in std_logic;
            branch_target_in : in std_logic_vector(63 downto 0);
            zero_in          : in std_logic;
            alu_result_in    : in std_logic_vector(63 downto 0);
            rd2_in           : in std_logic_vector(63 downto 0);
            rd_in            : in std_logic_vector(4 downto 0);
            funct3_in        : in std_logic_vector(2 downto 0);
            pc4_in           : in std_logic_vector(63 downto 0);
            reg_write_out  : out std_logic;
            mem_to_reg_out : out std_logic_vector(1 downto 0);
            mem_read_out, mem_write_out, branch_out, jump_out : out std_logic;
            branch_target_out : out std_logic_vector(63 downto 0);
            zero_out          : out std_logic;
            alu_result_out    : out std_logic_vector(63 downto 0);
            rd2_out           : out std_logic_vector(63 downto 0);
            rd_out            : out std_logic_vector(4 downto 0);
            funct3_out        : out std_logic_vector(2 downto 0);
            pc4_out           : out std_logic_vector(63 downto 0)
        );
    end component;

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
    signal done  : boolean := false;

    -- a taken beq: Branch = 1, Zero = 1, target 0x18
    signal ctrl_in  : std_logic_vector(5 downto 0) := "000001";  -- RegWrite MemtoReg(2) MemRead MemWrite Branch
    signal target_in, result_in, rd2_in : std_logic_vector(63 downto 0) := x"0000000000000018";
    signal zero_in  : std_logic := '1';
    signal rd_in    : std_logic_vector(4 downto 0) := "00000";

    signal ctrl_out : std_logic_vector(5 downto 0);
    signal target_out, result_out, rd2_out : std_logic_vector(63 downto 0);
    signal zero_out : std_logic;
    signal rd_out   : std_logic_vector(4 downto 0);
    signal funct3_out : std_logic_vector(2 downto 0);
    signal jump_out   : std_logic;
    signal pc4_out    : std_logic_vector(63 downto 0);

begin

    uut: ex_mem port map (
        clk => clk, reset => reset,
        reg_write_in => ctrl_in(5), mem_to_reg_in => ctrl_in(4 downto 3),
        mem_read_in => ctrl_in(2), mem_write_in => ctrl_in(1), branch_in => ctrl_in(0), jump_in => '0',
        branch_target_in => target_in, zero_in => zero_in, alu_result_in => result_in,
        rd2_in => rd2_in, rd_in => rd_in, funct3_in => "000", pc4_in => x"0000000000000024",
        reg_write_out => ctrl_out(5), mem_to_reg_out => ctrl_out(4 downto 3),
        mem_read_out => ctrl_out(2), mem_write_out => ctrl_out(1), branch_out => ctrl_out(0),
        jump_out => jump_out,
        branch_target_out => target_out, zero_out => zero_out, alu_result_out => result_out,
        rd2_out => rd2_out, rd_out => rd_out, funct3_out => funct3_out, pc4_out => pc4_out
    );

    clk <= not clk after 5 ns when not done else '0';

    process
    begin
        wait until rising_edge(clk);
        wait for 1 ns;
        assert ctrl_out = "000000" and zero_out = '0' and jump_out = '0'
            report "reset should clear EX/MEM (no branch taken after reset)" severity error;

        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert ctrl_out = "000001" and zero_out = '1' report "branch signals not passed" severity error;
        assert target_out = x"0000000000000018" report "branch target not passed" severity error;

        -- next: an sd of 0x55 to address 0x10
        ctrl_in   <= "000010";
        result_in <= x"0000000000000010";
        rd2_in    <= x"0000000000000055";
        zero_in   <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert ctrl_out = "000010" report "MemWrite not passed" severity error;
        assert result_out = x"0000000000000010" report "address not passed" severity error;
        assert rd2_out = x"0000000000000055" report "store data not passed" severity error;
        assert funct3_out = "000" report "funct3 not passed" severity error;
        assert pc4_out = x"0000000000000024" report "PC + 4 not passed" severity error;

        report "tb_ex_mem finished";
        done <= true;
        wait;
    end process;

end test;
