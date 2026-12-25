----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 20:43:22
-- Design Name: 
-- Module Name: sumador_Nbits_BrentKung_tb - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity sumador_Nbits_BrentKung_tb is
--  Port ( );
end sumador_Nbits_BrentKung_tb;

architecture Behavioral of sumador_Nbits_BrentKung_tb is
component sumador_Nbits_BrentKung
    Generic (N : integer := 3);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0);
           B : in STD_LOGIC_VECTOR (N downto 0);
           C_in : in STD_LOGIC;
           S : out STD_LOGIC_VECTOR (N+1 downto 0);
           C_out : out STD_LOGIC);
end component;
signal A, B : STD_LOGIC_VECTOR (7 downto 0);
signal C_in : STD_LOGIC;
signal S : STD_LOGIC_VECTOR (8 downto 0);
signal C_out : STD_LOGIC;
begin

DUT: sumador_Nbits_BrentKung
    generic map (N => 7)
    port map (A=>A, B=>B, C_in=>C_in, S=>S, C_out=>C_out);
    process begin
        C_in <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(70, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(5, 8));
        wait for 10 ns;
        C_in <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        wait for 10 ns;
        C_in <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(256, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(256, 8));
        wait for 10 ns;
    end process;

end Behavioral;
