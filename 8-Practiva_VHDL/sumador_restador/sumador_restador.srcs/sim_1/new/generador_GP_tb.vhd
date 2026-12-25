----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 20:01:37
-- Design Name: 
-- Module Name: generador_GP_tb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity generador_GP_tb is
--  Port ( );
end generador_GP_tb;

architecture Behavioral of generador_GP_tb is
component generador_GP
    Generic (N : integer := 3);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0);
           B : in STD_LOGIC_VECTOR (N downto 0);
           G : out STD_LOGIC_VECTOR (N downto 0);
           P : out STD_LOGIC_VECTOR (N downto 0));
end component;

signal A1, B1, G1, P1 : STD_LOGIC_VECTOR (3 downto 0);
signal A2, B2, G2, P2 : STD_LOGIC_VECTOR (7 downto 0);

begin
C1: generador_GP
    port map (A=>A1, B=>B1, G=>G1, P=>P1);
C2: generador_GP
    generic map (N => 7)
    port map (A=>A2, B=>B2, G=>G2, P=>P2);

process begin
    A1 <= "1010";
    B1 <= "1001";
    A2 <= "10101010";
    B2 <= "10011001";
    wait for 10 ns;
    A1 <= "1111";
    B1 <= "0000";
    A2 <= "11111111";
    B2 <= "00000000";
    wait for 10 ns;
    A1 <= "1110";
    B1 <= "1011";
    A2 <= "11101110";
    B2 <= "10111011";
    wait for 10 ns;
end process;

end Behavioral;
