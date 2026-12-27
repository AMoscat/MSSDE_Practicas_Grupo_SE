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
        -- TEST 1: 70 + 5 = 75
        C_in <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(70, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(5, 8));
        wait for 10 ns;
        assert unsigned(S) = 75
            report "ERROR: 70 + 5 should equal 75"
            severity error;

        -- TEST 2: 250 + 250 = 500
        C_in <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        wait for 10 ns;
        assert unsigned(S) = 500
            report "ERROR: 250 + 250 should equal 500"
            severity error;

        -- TEST 3: 0 + 0 + 1 = 1
        C_in <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        wait for 10 ns;
        assert unsigned(S) = 1
            report "ERROR: Carry input test failed"
            severity error;

        -- TEST 4: 256 + 256 + 1 (8-bit truncation)
        -- 256 becomes 0 because it exceeds 8 bits
        -- Expected result: 0 + 0 + 1 = 1
        C_in <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(256, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(256, 8));
        wait for 10 ns;
        assert unsigned(S) = 1
            report "ERROR TEST 4: 256 truncation test failed"
            severity error;
        assert C_out = '0'
            report "ERROR TEST 4: Incorrect carry output"
            severity error;

        -- TEST 5: 255 + 255 + 1 = 511
        -- Maximum possible result with 8-bit inputs
        C_in <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        wait for 10 ns;
        assert unsigned(S) = 511
            report "ERROR TEST 5: 255 + 255 + 1 should equal 511"
            severity error;
        assert C_out = '1'
            report "ERROR TEST 5: Carry output should be 1"
            severity error;
    end process;

end Behavioral;
