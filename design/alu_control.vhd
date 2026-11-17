-- alu_control.vhd
-- Picks the ALU operation, like the table on slide 23:
--   ALUOp 00 (ld, sd)  -> add       (address = register + offset)
--   ALUOp 01 (beq)     -> subtract  (equal when the result is 0)
--   ALUOp 10 (R-type)  -> depends on funct7 bit 30 and funct3:
--       add 0/000   sub 1/000   and 0/111   or 0/110   slt 0/010 (bonus)
--   ALUOp 11 (addi)    -> add. Bit 30 is part of the immediate here, not funct7,
--                         so it must not turn the add into a subtract.

library ieee;
use ieee.std_logic_1164.all;
use work.riscv_pkg.all;

entity alu_control is
    port (
        alu_op   : in  std_logic_vector(1 downto 0);
        funct3   : in  std_logic_vector(2 downto 0);   -- instr(14 downto 12)
        funct7b5 : in  std_logic;                      -- instr(30), 1 for sub
        op       : out std_logic_vector(3 downto 0)
    );
end alu_control;

architecture behavior of alu_control is
begin

    process (alu_op, funct3, funct7b5)
    begin
        case alu_op is
            when "00" =>
                op <= ALU_ADD;
            when "01" =>
                op <= ALU_SUB;
            when "10" =>
                if funct3 = "000" and funct7b5 = '1' then
                    op <= ALU_SUB;
                elsif funct3 = "000" then
                    op <= ALU_ADD;
                elsif funct3 = "111" then
                    op <= ALU_AND;
                elsif funct3 = "110" then
                    op <= ALU_OR;
                elsif funct3 = "010" then
                    op <= ALU_SLT;
                else
                    op <= ALU_ADD;   -- not supported yet
                end if;
            when others =>   -- "11": addi
                op <= ALU_ADD;
        end case;
    end process;

end behavior;
