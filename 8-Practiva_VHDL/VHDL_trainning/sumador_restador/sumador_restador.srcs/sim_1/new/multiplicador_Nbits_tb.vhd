library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Verificacion exhaustiva independiente de los ejemplos de clase.
entity verifica_multiplicador_Nbits is
    generic(w : positive);
end entity;
architecture sim of verifica_multiplicador_Nbits is
    constant m : positive := 2**w;
    subtype palabra is std_logic_vector(w-1 downto 0);
    signal a, b : palabra := (others=>'0');
    signal prod : std_logic_vector(2*w-1 downto 0);
begin
    unidad: entity work.multiplicador_Nbits generic map(w-1) port map(a,b,prod);
    process
    begin
        for i in 0 to m-1 loop
            for j in 0 to m-1 loop
                a <= std_logic_vector(to_unsigned(i,w));
                b <= std_logic_vector(to_unsigned(j,w));
                    wait for 10 ns;
                    assert unsigned(prod)=i*j
                        report "FALLO multiplicador_Nbits bits=" & integer'image(w)
                            & " A=" & integer'image(i) & " B=" & integer'image(j)
                        severity failure;
            end loop;
        end loop;
        report "OK multiplicador_Nbits bits=" & integer'image(w);
        wait;
    end process;
end architecture;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity multiplicador_Nbits_tb is
end multiplicador_Nbits_tb;
architecture Behavioral of multiplicador_Nbits_tb is
component multiplicador_Nbits
    Generic (N : integer := 3);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR(N downto 0);
           B : in STD_LOGIC_VECTOR(N downto 0);
           P : out STD_LOGIC_VECTOR(2*N+1 downto 0));
end component;

signal A, B : STD_LOGIC_VECTOR (7 downto 0);
signal P : STD_LOGIC_VECTOR (2*7+1 downto 0);

begin
    cuatro: entity work.verifica_multiplicador_Nbits generic map(4);
    ocho: entity work.verifica_multiplicador_Nbits generic map(8);

DUT: multiplicador_Nbits
    generic map (N => 7)
    port map (A=>A, B=>B, P=>P);

    process begin
    
        -- TEST 1: 10 * 20 = 200
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(10, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(20, 8));
        wait for 10 ns;
        assert unsigned(P) = 200
            report "ERROR TEST 1: 10 * 20 should equal 200"
            severity error;


        -- TEST 2: 0 * 100 = 0
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 8));
        wait for 10 ns;
        assert unsigned(P) = 0
            report "ERROR TEST 2: 0 * 100 should equal 0"
            severity error;


        -- TEST 3: 1 * 255 = 255
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        wait for 10 ns;
        assert unsigned(P) = 255
            report "ERROR TEST 3: 1 * 255 should equal 255"
            severity error;


        -- TEST 4: 2 * 128 = 256
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(128, 8));
        wait for 10 ns;
        assert unsigned(P) = 256
            report "ERROR TEST 4: 2 * 128 should equal 256"
            severity error;


        -- TEST 5: 15 * 15 = 225
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(15, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(15, 8));
        wait for 10 ns;
        assert unsigned(P) = 225
            report "ERROR TEST 5: 15 * 15 should equal 225"
            severity error;


        -- TEST 6: 100 * 100 = 10000
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(100, 8));
        wait for 10 ns;
        assert unsigned(P) = 10000
            report "ERROR TEST 6: 100 * 100 should equal 10000"
            severity error;


        -- TEST 7: 127 * 2 = 254
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(127, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 8));
        wait for 10 ns;
        assert unsigned(P) = 254
            report "ERROR TEST 7: 127 * 2 should equal 254"
            severity error;


        -- TEST 8: 128 * 2 = 256
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(128, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 8));
        wait for 10 ns;
        assert unsigned(P) = 256
            report "ERROR TEST 8: 128 * 2 should equal 256"
            severity error;


        -- TEST 9: 255 * 2 = 510
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(2, 8));
        wait for 10 ns;
        assert unsigned(P) = 510
            report "ERROR TEST 9: 255 * 2 should equal 510"
            severity error;


        -- TEST 10: 255 * 255 = 65025
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        wait for 10 ns;
        assert unsigned(P) = 65025
            report "ERROR TEST 10: 255 * 255 should equal 65025"
            severity error;


        -- TEST 11: 255 * 0 = 0
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        wait for 10 ns;
        assert unsigned(P) = 0
            report "ERROR TEST 11: 255 * 0 should equal 0"
            severity error;


        -- TEST 12: 16 * 16 = 256
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(16, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(16, 8));
        wait for 10 ns;
        assert unsigned(P) = 256
            report "ERROR TEST 12: 16 * 16 should equal 256"
            severity error;

        wait;
    end process;
end Behavioral;