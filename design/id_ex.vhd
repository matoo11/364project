-- id_ex.vhd
-- Pipeline register between ID and EX.
-- Carries everything EX needs (register values, immediate, PC, funct bits)
-- plus the control signals for EX, MEM and WB. Each stage takes its own group
-- and passes the rest on, like the "Pipelined Control" slide.
-- rd is carried along so WB writes the right register (slide 61).

library ieee;
use ieee.std_logic_1164.all;

entity id_ex is
    port (
        clk, reset : in std_logic;

        -- control: WB
        reg_write_in  : in std_logic;
        mem_to_reg_in : in std_logic_vector(1 downto 0);
        -- control: M
        mem_read_in, mem_write_in, branch_in, jump_in : in std_logic;
        -- control: EX
        alu_src_in : in std_logic;
        alu_op_in  : in std_logic_vector(1 downto 0);
        lui_in     : in std_logic;

        pc_in       : in std_logic_vector(63 downto 0);
        rd1_in      : in std_logic_vector(63 downto 0);
        rd2_in      : in std_logic_vector(63 downto 0);
        imm_in      : in std_logic_vector(63 downto 0);
        funct3_in   : in std_logic_vector(2 downto 0);
        funct7b5_in : in std_logic;
        rd_in       : in std_logic_vector(4 downto 0);

        reg_write_out  : out std_logic := '0';
        mem_to_reg_out : out std_logic_vector(1 downto 0) := (others => '0');
        mem_read_out, mem_write_out, branch_out, jump_out : out std_logic := '0';
        alu_src_out : out std_logic := '0';
        alu_op_out  : out std_logic_vector(1 downto 0) := (others => '0');
        lui_out     : out std_logic := '0';

        pc_out       : out std_logic_vector(63 downto 0) := (others => '0');
        rd1_out      : out std_logic_vector(63 downto 0) := (others => '0');
        rd2_out      : out std_logic_vector(63 downto 0) := (others => '0');
        imm_out      : out std_logic_vector(63 downto 0) := (others => '0');
        funct3_out   : out std_logic_vector(2 downto 0) := (others => '0');
        funct7b5_out : out std_logic := '0';
        rd_out       : out std_logic_vector(4 downto 0) := (others => '0')
    );
end id_ex;

architecture behavior of id_ex is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                -- control signals to 0: the instruction in EX does nothing
                reg_write_out  <= '0';
                mem_to_reg_out <= "00";
                mem_read_out   <= '0';
                mem_write_out  <= '0';
                branch_out     <= '0';
                jump_out       <= '0';
                alu_src_out    <= '0';
                alu_op_out     <= "00";
                lui_out        <= '0';
                pc_out         <= (others => '0');
                rd1_out        <= (others => '0');
                rd2_out        <= (others => '0');
                imm_out        <= (others => '0');
                funct3_out     <= "000";
                funct7b5_out   <= '0';
                rd_out         <= "00000";
            else
                reg_write_out  <= reg_write_in;
                mem_to_reg_out <= mem_to_reg_in;
                mem_read_out   <= mem_read_in;
                mem_write_out  <= mem_write_in;
                branch_out     <= branch_in;
                jump_out       <= jump_in;
                alu_src_out    <= alu_src_in;
                alu_op_out     <= alu_op_in;
                lui_out        <= lui_in;
                pc_out         <= pc_in;
                rd1_out        <= rd1_in;
                rd2_out        <= rd2_in;
                imm_out        <= imm_in;
                funct3_out     <= funct3_in;
                funct7b5_out   <= funct7b5_in;
                rd_out         <= rd_in;
            end if;
        end if;
    end process;
end behavior;
