library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity multiplicador_Nbits is
    Generic (N : integer);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR(N downto 0);
           B : in STD_LOGIC_VECTOR(N downto 0);
           P : out STD_LOGIC_VECTOR(2*N+1 downto 0));
end multiplicador_Nbits;

architecture Behavioral of multiplicador_Nbits is
begin
    P <= STD_LOGIC_VECTOR(unsigned(A) * unsigned(B));
end Behavioral;