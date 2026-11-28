-- mem_wb.vhd
-- Pipeline register between MEM and WB.
-- Carries the loaded value, the ALU result and PC + 4 (MemtoReg picks one of them),
-- the destination register and the WB control signals.

library ieee;
use ieee.std_logic_1164.all;

entity mem_wb is
    port (
        clk, reset : in std_logic;

        reg_write_in  : in std_logic;
        mem_to_reg_in : in std_logic_vector(1 downto 0);
        mem_data_in   : in std_logic_vector(63 downto 0);
        alu_result_in : in std_logic_vector(63 downto 0);
        rd_in         : in std_logic_vector(4 downto 0);
        pc4_in        : in std_logic_vector(63 downto 0);

        reg_write_out  : out std_logic := '0';
        mem_to_reg_out : out std_logic_vector(1 downto 0) := (others => '0');
        mem_data_out   : out std_logic_vector(63 downto 0) := (others => '0');
        alu_result_out : out std_logic_vector(63 downto 0) := (others => '0');
        rd_out         : out std_logic_vector(4 downto 0) := (others => '0');
        pc4_out        : out std_logic_vector(63 downto 0) := (others => '0')
    );
end mem_wb;

architecture behavior of mem_wb is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                reg_write_out  <= '0';
                mem_to_reg_out <= "00";
                mem_data_out   <= (others => '0');
                alu_result_out <= (others => '0');
                rd_out         <= "00000";
                pc4_out        <= (others => '0');
            else
                reg_write_out  <= reg_write_in;
                mem_to_reg_out <= mem_to_reg_in;
                mem_data_out   <= mem_data_in;
                alu_result_out <= alu_result_in;
                rd_out         <= rd_in;
                pc4_out        <= pc4_in;
            end if;
        end if;
    end process;
end behavior;
