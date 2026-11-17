-- tb_control.vhd
-- Checks every row of the control table for R-type, ld, sd and beq,
-- and that an unknown opcode turns everything off.

library ieee;
use ieee.std_logic_1164.all;

entity tb_control is
end tb_control;

architecture test of tb_control is

    component control
        port (
            opcode                                   : in  std_logic_vector(6 downto 0);
            alu_src, reg_write                       : out std_logic;
            mem_to_reg                               : out std_logic_vector(1 downto 0);
            mem_read, mem_write, branch              : out std_logic;
            alu_op                                   : out std_logic_vector(1 downto 0);
            lui                                      : out std_logic;
            jump                                     : out std_logic
        );
    end component;

    signal opcode : std_logic_vector(6 downto 0);
    signal alu_src, reg_write, mem_read, mem_write, branch : std_logic;
    signal mem_to_reg : std_logic_vector(1 downto 0);
    signal alu_op : std_logic_vector(1 downto 0);
    signal lui    : std_logic;
    signal jump   : std_logic;

    -- all signals in one vector, in the table's order, so each row is one compare:
    -- ALUSrc MemtoReg(2) RegWrite MemRead MemWrite Branch ALUOp(2)
    signal sigs : std_logic_vector(8 downto 0);

begin

    uut: control port map (opcode => opcode, alu_src => alu_src, mem_to_reg => mem_to_reg,
                           reg_write => reg_write, mem_read => mem_read,
                           mem_write => mem_write, branch => branch, alu_op => alu_op,
                           lui => lui, jump => jump);

    sigs <= alu_src & mem_to_reg & reg_write & mem_read & mem_write & branch & alu_op;

    process
    begin
        opcode <= "0110011";   -- R-type
        wait for 10 ns;
        assert sigs = "000100010" report "R-type signals wrong" severity error;

        opcode <= "0000011";   -- ld
        wait for 10 ns;
        assert sigs = "101110000" report "ld signals wrong" severity error;

        -- sd and beq: MemtoReg is XX in the table, our design gives 00
        opcode <= "0100011";   -- sd
        wait for 10 ns;
        assert sigs = "100001000" report "sd signals wrong" severity error;

        opcode <= "1100011";   -- beq
        wait for 10 ns;
        assert sigs = "000000101" report "beq signals wrong" severity error;

        opcode <= "0010011";   -- addi
        wait for 10 ns;
        assert sigs = "100100011" report "addi signals wrong" severity error;
        assert lui = '0' report "lui must be 0 for addi" severity error;

        opcode <= "0110111";   -- lui
        wait for 10 ns;
        assert sigs = "100100000" and lui = '1' report "lui signals wrong" severity error;

        opcode <= "1101111";   -- jal
        wait for 10 ns;
        assert reg_write = '1' and mem_to_reg = "10" and jump = '1' and branch = '0' report "jal signals wrong" severity error;

        opcode <= "1111111";   -- not an instruction we know
        wait for 10 ns;
        assert sigs = "000000000" and jump = '0' and lui = '0' report "unknown opcode should do nothing" severity error;

        report "tb_control finished";
        wait;
    end process;

end test;
