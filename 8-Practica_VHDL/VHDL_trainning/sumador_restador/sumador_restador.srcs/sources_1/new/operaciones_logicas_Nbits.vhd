library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity operaciones_logicas_Nbits is
    Generic (N : integer);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0);
           B : in STD_LOGIC_VECTOR (N downto 0);
           Sel : in STD_LOGIC_VECTOR (1 downto 0);
           Z : out STD_LOGIC_VECTOR (N downto 0));
end operaciones_logicas_Nbits;

architecture Behavioral of operaciones_logicas_Nbits is

begin

with Sel select
    Z <= A and B when "00",
        A or B when "01",
        A xor B when "10",
        not A when "11",
        (others => 'X') when others;

end Behavioral;
