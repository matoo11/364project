-- imm_gen.vhd
-- Immediate generator: takes the immediate bits out of the instruction
-- and sign-extends them to 64 bits. Which bits depends on the format:
--   I-type (ld, addi)  imm[11:0] = instr[31:20]
--   S-type (sd)        imm[11:0] = instr[31:25] & instr[11:7]
--   B-type (beq)       imm[12:1] = instr[31] & instr[7] & instr[30:25] & instr[11:8]
--   U-type (lui)       imm[31:12] = instr[31:12], the low 12 bits are 0
--   J-type (jal)       imm[20:1] = instr[31] & instr[19:12] & instr[20] & instr[30:21]
--
-- For branches and jal the output is the offset divided by 2 (bit 0 is always 0 so it
-- is not stored in the instruction). Like slide 17, the datapath shifts it left 1 place
-- before adding it to the PC.

library ieee;
use ieee.std_logic_1164.all;
use work.riscv_pkg.all;

entity imm_gen is
    port (
        instr : in  std_logic_vector(31 downto 0);
        imm   : out std_logic_vector(63 downto 0) := (others => '0')
    );
end imm_gen;

architecture behavior of imm_gen is
    signal opcode : std_logic_vector(6 downto 0);
    signal sign   : std_logic_vector(51 downto 0);   -- copies of the sign bit (instr 31)
begin

    opcode <= instr(6 downto 0);
    sign   <= (others => instr(31));

    process (opcode, instr, sign)
    begin
        case opcode is
            when OP_LOAD | OP_ITYPE =>
                imm <= sign & instr(31 downto 20);
            when OP_STORE =>
                imm <= sign & instr(31 downto 25) & instr(11 downto 7);
            when OP_BRANCH =>
                imm <= sign & instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8);
            when OP_JAL =>
                imm <= sign(43 downto 0) & instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21);
            when OP_LUI =>
                imm <= sign(31 downto 0) & instr(31 downto 12) & x"000";
            when others =>
                imm <= (others => '0');   -- R-type has no immediate
        end case;
    end process;

end behavior;
