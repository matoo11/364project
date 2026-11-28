-- alu.vhd
-- 64-bit ALU. The 4-bit operation comes from the ALU control (codes in riscv_pkg):
--   0000 AND   0001 OR   0010 add   0110 subtract   0111 set on less than (slt)
-- zero = 1 when the result is 0. beq uses it: it subtracts the two registers
-- and branches if the result is 0, which means they were equal.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.riscv_pkg.all;

entity alu is
    port (
        a      : in  std_logic_vector(63 downto 0);
        b      : in  std_logic_vector(63 downto 0);
        op     : in  std_logic_vector(3 downto 0);
        result : out std_logic_vector(63 downto 0) := (others => '0');
        zero   : out std_logic
    );
end alu;

architecture behavior of alu is
    signal res : std_logic_vector(63 downto 0) := (others => '0');
begin

    process (a, b, op)
    begin
        case op is
            when ALU_AND => res <= a and b;
            when ALU_OR  => res <= a or b;
            when ALU_ADD => res <= std_logic_vector(signed(a) + signed(b));
            when ALU_SUB => res <= std_logic_vector(signed(a) - signed(b));
            when ALU_SLT =>
                -- 1 if a < b (as signed numbers), otherwise 0
                if signed(a) < signed(b) then
                    res <= x"0000000000000001";
                else
                    res <= x"0000000000000000";
                end if;
            when others  => res <= (others => '0');
        end case;
    end process;

    result <= res;
    zero   <= '1' when res = x"0000000000000000" else '0';

end behavior;
