-- control.vhd
-- Main control unit: looks at the opcode and sets the control signals
-- (slide 25 and the "Datapath With Control" slide).
--
--            ALUSrc MemtoReg RegWrite MemRead MemWrite Branch ALUOp
--   R-type     0       00       1        0       0       0     10
--   ld         1       01       1        1       0       0     00
--   sd         1       XX       0        0       1       0     00
--   beq        0       XX       0        0       0       1     01
--   addi       1       00       1        0       0       0     11   (bonus)
--   lui        1       00       1        0       0       0     00   + lui = 1 (bonus)
--   jal        0       10       1        0       0       0     00   + jump = 1 (bonus)
--
-- MemtoReg has 2 bits because jal adds a third thing to write back:
--   00 ALU result, 01 value loaded from memory, 10 PC + 4 (the return address).
--
-- ALUOp 11 is not used by the base instructions, so it is used for "I-type ALU".
-- lui = 1 makes the first ALU input 0, so the ALU gives 0 + imm (the rs1 bits of
-- a lui instruction are part of its immediate, not a register number).
-- jump = 1 always takes the branch target (PC + offset), with no condition.
--
-- Anything else gets all zeros, so it changes nothing (works as a nop).

library ieee;
use ieee.std_logic_1164.all;
use work.riscv_pkg.all;

entity control is
    port (
        opcode     : in  std_logic_vector(6 downto 0);
        alu_src    : out std_logic;
        mem_to_reg : out std_logic_vector(1 downto 0);
        reg_write  : out std_logic;
        mem_read   : out std_logic;
        mem_write  : out std_logic;
        branch     : out std_logic;
        alu_op     : out std_logic_vector(1 downto 0);
        lui        : out std_logic;
        jump       : out std_logic
    );
end control;

architecture behavior of control is
begin

    process (opcode)
    begin
        -- start from "do nothing" and turn on only what the instruction needs
        alu_src    <= '0';
        mem_to_reg <= "00";
        reg_write  <= '0';
        mem_read   <= '0';
        mem_write  <= '0';
        branch     <= '0';
        alu_op     <= "00";
        lui        <= '0';
        jump       <= '0';

        case opcode is
            when OP_RTYPE =>
                reg_write <= '1';
                alu_op    <= "10";

            when OP_LOAD =>
                alu_src    <= '1';
                mem_to_reg <= "01";
                reg_write  <= '1';
                mem_read   <= '1';

            when OP_STORE =>
                alu_src   <= '1';
                mem_write <= '1';

            when OP_BRANCH =>
                branch <= '1';
                alu_op <= "01";

            when OP_ITYPE =>   -- addi
                alu_src   <= '1';
                reg_write <= '1';
                alu_op    <= "11";

            when OP_LUI =>
                alu_src   <= '1';
                reg_write <= '1';
                lui       <= '1';

            when OP_JAL =>
                reg_write  <= '1';
                mem_to_reg <= "10";   -- write PC + 4
                jump       <= '1';

            when others =>
                null;
        end case;
    end process;

end behavior;
