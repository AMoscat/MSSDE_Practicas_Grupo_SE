library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity divisor_Nbits_tb is
end divisor_Nbits_tb;
architecture Behavioral of divisor_Nbits_tb is
component divisor_Nbits
    Generic (N : integer := 3);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR(N downto 0);
           B : in STD_LOGIC_VECTOR(N downto 0);
           Q : out STD_LOGIC_VECTOR(N downto 0);
           R : out STD_LOGIC_VECTOR(N downto 0));
end component;

signal A, B, Q, R : STD_LOGIC_VECTOR (10 downto 0);

begin
DUT: divisor_Nbits
    generic map (N => 10)
    port map (A=>A, B=>B, Q=>Q, R=>R);

    process begin

        -- TEST 1: 100 / 10 = 10, remainder 0
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(10, 11));
        wait for 10 ns;
        assert unsigned(Q) = 10 and unsigned(R) = 0
            report "ERROR TEST 1"
            severity error;


        -- TEST 2: 101 / 10 = 10, remainder 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(101, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(10, 11));
        wait for 10 ns;
        assert unsigned(Q) = 10 and unsigned(R) = 1
            report "ERROR TEST 2"
            severity error;


        -- TEST 3: 100 / 3 = 33, remainder 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(3, 11));
        wait for 10 ns;
        assert unsigned(Q) = 33 and unsigned(R) = 1
            report "ERROR TEST 3"
            severity error;


        -- TEST 4: 2047 / 1 = 2047
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2047, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 11));
        wait for 10 ns;
        assert unsigned(Q) = 2047 and unsigned(R) = 0
            report "ERROR TEST 4"
            severity error;


        -- TEST 5: 2047 / 2047 = 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2047, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2047, 11));
        wait for 10 ns;
        assert unsigned(Q) = 1 and unsigned(R) = 0
            report "ERROR TEST 5"
            severity error;


        -- TEST 6: 0 / 100 = 0
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 11));
        wait for 10 ns;
        assert unsigned(Q) = 0 and unsigned(R) = 0
            report "ERROR TEST 6"
            severity error;


        -- TEST 7: 1 / 2 = 0, remainder 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 11));
        wait for 10 ns;
        assert unsigned(Q) = 0 and unsigned(R) = 1
            report "ERROR TEST 7"
            severity error;


        -- TEST 8: 2047 / 2 = 1023, remainder 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2047, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 11));
        wait for 10 ns;
        assert unsigned(Q) = 1023 and unsigned(R) = 1
            report "ERROR TEST 8"
            severity error;


        -- TEST 9: 2046 / 2 = 1023
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2046, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 11));
        wait for 10 ns;
        assert unsigned(Q) = 1023 and unsigned(R) = 0
            report "ERROR TEST 9"
            severity error;


        -- TEST 10: 1024 / 2 = 512
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(1024, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 11));
        wait for 10 ns;
        assert unsigned(Q) = 512 and unsigned(R) = 0
            report "ERROR TEST 10"
            severity error;


        -- TEST 11: 1023 / 1024 = 0, remainder 1023
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(1023, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(1024, 11));
        wait for 10 ns;
        assert unsigned(Q) = 0 and unsigned(R) = 1023
            report "ERROR TEST 11"
            severity error;


        -- TEST 12: 2047 / 3 = 682, remainder 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2047, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(3, 11));
        wait for 10 ns;
        assert unsigned(Q) = 682 and unsigned(R) = 1
            report "ERROR TEST 12"
            severity error;


        -- TEST 13: 2000 / 100 = 20
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2000, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 11));
        wait for 10 ns;
        assert unsigned(Q) = 20 and unsigned(R) = 0
            report "ERROR TEST 13"
            severity error;


        -- TEST 14: 2047 / 2046 = 1, remainder 1
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2047, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2046, 11));
        wait for 10 ns;
        assert unsigned(Q) = 1 and unsigned(R) = 1
            report "ERROR TEST 14"
            severity error;


        -- TEST 15: 100 / 0 = 0 (defined behavior)
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 11));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 11));
        wait for 10 ns;
        assert unsigned(Q) = 0 and unsigned(R) = 0
            report "ERROR TEST 15"
            severity error;

    end process;
end Behavioral;