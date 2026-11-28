-- ex_mem.vhd
-- Pipeline register between EX and MEM.
-- Carries the ALU result (the address for ld/sd), the value sd stores,
-- the branch target and Zero (the branch is decided in MEM, slide 86; for bne the
-- pipeline puts "not zero" here, so it is really "the branch condition is true"),
-- the destination register, funct3 (ld/sd or lb/sb size for the data memory),
-- PC + 4 (what jal writes back), and the M and WB control signals.

library ieee;
use ieee.std_logic_1164.all;

entity ex_mem is
    port (
        clk, reset : in std_logic;

        reg_write_in  : in std_logic;                          -- WB
        mem_to_reg_in : in std_logic_vector(1 downto 0);
        mem_read_in, mem_write_in, branch_in, jump_in : in std_logic;   -- M

        branch_target_in : in std_logic_vector(63 downto 0);
        zero_in          : in std_logic;
        alu_result_in    : in std_logic_vector(63 downto 0);
        rd2_in           : in std_logic_vector(63 downto 0);   -- data for sd
        rd_in            : in std_logic_vector(4 downto 0);
        funct3_in        : in std_logic_vector(2 downto 0);
        pc4_in           : in std_logic_vector(63 downto 0);

        reg_write_out  : out std_logic := '0';
        mem_to_reg_out : out std_logic_vector(1 downto 0) := (others => '0');
        mem_read_out, mem_write_out, branch_out, jump_out : out std_logic := '0';

        branch_target_out : out std_logic_vector(63 downto 0) := (others => '0');
        zero_out          : out std_logic := '0';
        alu_result_out    : out std_logic_vector(63 downto 0) := (others => '0');
        rd2_out           : out std_logic_vector(63 downto 0) := (others => '0');
        rd_out            : out std_logic_vector(4 downto 0) := (others => '0');
        funct3_out        : out std_logic_vector(2 downto 0) := (others => '0');
        pc4_out           : out std_logic_vector(63 downto 0) := (others => '0')
    );
end ex_mem;

architecture behavior of ex_mem is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                reg_write_out     <= '0';
                mem_to_reg_out    <= "00";
                mem_read_out      <= '0';
                mem_write_out     <= '0';
                branch_out        <= '0';
                jump_out          <= '0';
                branch_target_out <= (others => '0');
                zero_out          <= '0';
                alu_result_out    <= (others => '0');
                rd2_out           <= (others => '0');
                rd_out            <= "00000";
                funct3_out        <= "000";
                pc4_out           <= (others => '0');
            else
                reg_write_out     <= reg_write_in;
                mem_to_reg_out    <= mem_to_reg_in;
                mem_read_out      <= mem_read_in;
                mem_write_out     <= mem_write_in;
                branch_out        <= branch_in;
                jump_out          <= jump_in;
                branch_target_out <= branch_target_in;
                zero_out          <= zero_in;
                alu_result_out    <= alu_result_in;
                rd2_out           <= rd2_in;
                rd_out            <= rd_in;
                funct3_out        <= funct3_in;
                pc4_out           <= pc4_in;
            end if;
        end if;
    end process;
end behavior;
