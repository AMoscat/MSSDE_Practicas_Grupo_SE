----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 17:40:40
-- Design Name: 
-- Module Name: unidad_logica_4bits_tb - Behavioral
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

entity unidad_logica_4bits_tb is
--  Port ( );
end unidad_logica_4bits_tb;

architecture Behavioral of unidad_logica_4bits_tb is
component unidad_logica_4bits is
    Port ( A : in STD_LOGIC_VECTOR (2 downto 0);
           B : in STD_LOGIC_VECTOR (2 downto 0);
           Sel : in STD_LOGIC_VECTOR (1 downto 0);
           Z : out STD_LOGIC_VECTOR (2 downto 0));
end component;

signal A_i : STD_LOGIC_VECTOR (2 downto 0);
signal B_i : STD_LOGIC_VECTOR (2 downto 0);
signal Sel_i : STD_LOGIC_VECTOR (1 downto 0);
signal Z_o : STD_LOGIC_VECTOR (2 downto 0);

begin

UL1 : unidad_logica_4bits port map(A=>A_i, B=>B_i, Sel=>Sel_i, Z=>Z_o);

process begin

A_i <= "101";
B_i <= "110";
Sel_i <= "00";  --A and B
wait for 20 ns;
Sel_i <= "01";  -- A or B
wait for 20 ns;
Sel_i <= "10";  -- A xor B
wait for 20 ns;
Sel_i <= "11";  -- not A
wait for 20 ns;

end process;
end Behavioral;
