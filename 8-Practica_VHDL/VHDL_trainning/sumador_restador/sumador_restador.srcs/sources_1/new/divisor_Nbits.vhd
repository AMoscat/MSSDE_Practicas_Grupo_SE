library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divisor_Nbits is
    Generic (N : integer);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR(N downto 0);
           B : in STD_LOGIC_VECTOR(N downto 0);
           Q : out STD_LOGIC_VECTOR(N downto 0);
           R : out STD_LOGIC_VECTOR(N downto 0));
end divisor_Nbits;

architecture Behavioral of divisor_Nbits is
begin
    Q <= STD_LOGIC_VECTOR(unsigned(A) / unsigned(B)) when unsigned(B) /= 0
        else (others => '0');

    R <= STD_LOGIC_VECTOR(unsigned(A) mod unsigned(B)) when unsigned(B) /= 0
        else (others => '0');
end Behavioral;