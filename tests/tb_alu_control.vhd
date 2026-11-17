-- tb_alu_control.vhd
-- Goes through the rows of the ALU control table (slide 23).

library ieee;
use ieee.std_logic_1164.all;

entity tb_alu_control is
end tb_alu_control;

architecture test of tb_alu_control is

    component alu_control
        port (
            alu_op   : in  std_logic_vector(1 downto 0);
            funct3   : in  std_logic_vector(2 downto 0);
            funct7b5 : in  std_logic;
            op       : out std_logic_vector(3 downto 0)
        );
    end component;

    signal alu_op   : std_logic_vector(1 downto 0);
    signal funct3   : std_logic_vector(2 downto 0);
    signal funct7b5 : std_logic;
    signal op       : std_logic_vector(3 downto 0);

begin

    uut: alu_control port map (alu_op => alu_op, funct3 => funct3, funct7b5 => funct7b5, op => op);

    process
    begin
        -- ld / sd: add, whatever the funct bits are (ld has funct3 = 011)
        alu_op <= "00";  funct3 <= "011";  funct7b5 <= '0';
        wait for 10 ns;
        assert op = "0010" report "ld/sd should add" severity error;

        -- beq: subtract
        alu_op <= "01";  funct3 <= "000";  funct7b5 <= '0';
        wait for 10 ns;
        assert op = "0110" report "beq should subtract" severity error;

        -- R-type
        alu_op <= "10";  funct3 <= "000";  funct7b5 <= '0';
        wait for 10 ns;
        assert op = "0010" report "add wrong" severity error;

        funct3 <= "000";  funct7b5 <= '1';
        wait for 10 ns;
        assert op = "0110" report "sub wrong" severity error;

        funct3 <= "111";  funct7b5 <= '0';
        wait for 10 ns;
        assert op = "0000" report "and wrong" severity error;

        funct3 <= "110";  funct7b5 <= '0';
        wait for 10 ns;
        assert op = "0001" report "or wrong" severity error;

        funct3 <= "010";  funct7b5 <= '0';
        wait for 10 ns;
        assert op = "0111" report "slt wrong" severity error;

        -- addi with a negative immediate: bit 30 is 1 but it must still add
        alu_op <= "11";  funct3 <= "000";  funct7b5 <= '1';
        wait for 10 ns;
        assert op = "0010" report "addi should add even when bit 30 is 1" severity error;

        report "tb_alu_control finished";
        wait;
    end process;

end test;
