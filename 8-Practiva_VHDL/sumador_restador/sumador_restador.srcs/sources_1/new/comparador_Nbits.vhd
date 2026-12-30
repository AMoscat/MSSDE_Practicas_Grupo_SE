library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity comparador_Nbits is
    generic (N : natural := 7); -- indice superior
    port (A, B : in std_logic_vector(N downto 0);
          igual, mayor : out std_logic_vector(N downto 0));
end comparador_Nbits;

architecture Behavioral of comparador_Nbits is
    constant uno : std_logic_vector(N downto 0) := std_logic_vector(to_unsigned(1,N+1));
begin
    igual <= uno when A = B else (others => '0');
    mayor <= uno when unsigned(A) > unsigned(B) else (others => '0');
end Behavioral;
