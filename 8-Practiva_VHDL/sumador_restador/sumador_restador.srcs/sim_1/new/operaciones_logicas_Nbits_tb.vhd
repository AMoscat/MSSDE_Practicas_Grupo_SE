library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity operaciones_logicas_Nbits_tb is
--  Port ( );
end operaciones_logicas_Nbits_tb;

architecture Behavioral of operaciones_logicas_Nbits_tb is
component operaciones_logicas_Nbits is
    Generic (N : integer := 3);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0);
           B : in STD_LOGIC_VECTOR (N downto 0);
           Sel : in STD_LOGIC_VECTOR (1 downto 0);
           Z : out STD_LOGIC_VECTOR (N downto 0));
end component;

signal A_i : STD_LOGIC_VECTOR (3 downto 0);
signal B_i : STD_LOGIC_VECTOR (3 downto 0);
signal Sel_i : STD_LOGIC_VECTOR (1 downto 0);
signal Z_o : STD_LOGIC_VECTOR (3 downto 0);

begin

UL1 : operaciones_logicas_Nbits
    generic map (N => 3)
    port map(A=>A_i, B=>B_i, Sel=>Sel_i, Z=>Z_o);

process begin

    -- TEST 1: 1011 and 1101 = 1001  
    A_i <= "1011";
    B_i <= "1101";
    Sel_i <= "00";  --A and B
    wait for 10 ns;
    assert Z_o = "1001"
        report "ERROR: 1011 and 1101 should equal 1001"
        severity error;

    -- TEST 2: 0010 or 0111 = 0111
    A_i <= "0010";
    B_i <= "0111";
    Sel_i <= "01";  -- A or B
    wait for 10 ns;
    assert Z_o = "0111"
        report "ERROR: 0010 or 0111 should equal 0111"
        severity error;

    -- TEST 3: 1010 xor 1100 = 0110
    A_i <= "1010";
    B_i <= "1100";
    Sel_i <= "10";  -- A xor B
    wait for 10 ns;
    assert Z_o = "0110"
        report "ERROR: 1010 xor 1100 should equal 0110"
        severity error;

    -- TEST 4: not 0011 = 1100
    A_i <= "0011";
    Sel_i <= "11";  -- not A
    wait for 10 ns;
    assert Z_o = "1100"
        report "ERROR: not 0011 should equal 1100"
        severity error;

end process;
end Behavioral;
