library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Verificacion exhaustiva independiente de los ejemplos de clase.
entity verifica_sumador_restador_Nbits_overflow is
    generic(w : positive);
end entity;
architecture sim of verifica_sumador_restador_Nbits_overflow is
    constant m : positive := 2**w;
    subtype palabra is std_logic_vector(w-1 downto 0);
    signal a, b : palabra := (others=>'0');
    signal sel : std_logic_vector(1 downto 0) := "00";
    signal s : std_logic_vector(w downto 0);
    signal carry, ov : std_logic;
    function flag(valor : boolean) return std_logic is
    begin
        if valor then return '1'; else return '0'; end if;
    end function;
begin
    unidad: entity work.sumador_restador_Nbits_overflow generic map(w-1) port map(a,b,sel(0),s,carry,ov);
    process
        variable v, h : integer;
    begin
        for i in 0 to m-1 loop
            for j in 0 to m-1 loop
                a <= std_logic_vector(to_unsigned(i,w));
                b <= std_logic_vector(to_unsigned(j,w));
                for k in 0 to 1 loop
                    sel <= std_logic_vector(to_unsigned(k,2));
                    wait for 10 ns;
                    if k=0 then
                        v := i+j;
                        h := to_integer(signed(a))+to_integer(signed(b));
                    else
                        -- En resta el bit superior representa ausencia de prestamo.
                        v := i-j+m;
                        h := to_integer(signed(a))-to_integer(signed(b));
                    end if;
                    assert unsigned(s)=v and carry=flag(v>=m) and ov=flag(h>=m/2 or h< -m/2)
                        report "FALLO sumador_restador_Nbits_overflow bits=" & integer'image(w)
                            & " A=" & integer'image(i) & " B=" & integer'image(j) & " sel=" & integer'image(k)
                        severity failure;
                end loop;
            end loop;
        end loop;
        report "OK sumador_restador_Nbits_overflow bits=" & integer'image(w);
        wait;
    end process;
end architecture;


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sumador_restador_Nbits_overflow_tb is
end sumador_restador_Nbits_overflow_tb;
architecture Behavioral of sumador_restador_Nbits_overflow_tb is
component sumador_restador_Nbits_overflow
    Generic (N : integer := 3);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0); B : in STD_LOGIC_VECTOR (N downto 0); S_R : in STD_LOGIC;
           S : out STD_LOGIC_VECTOR (N+1 downto 0); overflow_unsigned : out STD_LOGIC; overflow_signed : out STD_LOGIC);
end component;

signal A, B : STD_LOGIC_VECTOR (7 downto 0);
signal S_R : STD_LOGIC;
signal S : STD_LOGIC_VECTOR (8 downto 0);
signal overflow_unsigned, overflow_signed : STD_LOGIC;

begin
    cuatro: entity work.verifica_sumador_restador_Nbits_overflow generic map(4);
    ocho: entity work.verifica_sumador_restador_Nbits_overflow generic map(8);

DUT: sumador_restador_Nbits_overflow
    generic map (N => 7)
    port map (A=>A, B=>B, S_R=>S_R, S=>S, overflow_unsigned=>overflow_unsigned, overflow_signed=>overflow_signed);

    -- Unsigned overflow if unsigned and not 0 <= S <= 255 and Signed overflow if signed and not -128 <= S <= 127

    process begin
        -- TEST 1: 70 + 5 = 75
        S_R <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(70, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(5, 8));
        wait for 10 ns;
        assert unsigned(S) = 75
            report "ERROR: 70 + 5 should equal 75"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 1: overflow unsigned should be 0"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 1: overflow signed should be 0"
            severity error;

        -- TEST 2: 250 + 250 = 500
        S_R <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        wait for 10 ns;
        assert unsigned(S) = 500
            report "ERROR: 250 + 250 should equal 500"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 2: overflow unsigned should be 1"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 2: overflow signed should be 0"
            severity error;

        -- TEST 3: 3 + 5 = 8
        S_R <= '0';
        A <= STD_LOGIC_VECTOR (TO_SIGNED(3, 8));
        B <= STD_LOGIC_VECTOR(TO_SIGNED(5, 8));
        wait for 10 ns;
        assert unsigned(S) = 8
            report "ERROR: 3 + 5 should equal 8"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 3: overflow unsigned should be 0"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 3: overflow signed should be 0"
            severity error;

        -- TEST 4: 1 - -3 = 4;
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_SIGNED(1,8));
        B <= STD_LOGIC_VECTOR(TO_SIGNED(-3,8)); -- 0011(3) -> 1100+1 -> 1101(13/d)
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 4
            report "ERROR: 1 - -3 should equal 4"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 4: overflow unsigned should be 0"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 4: overflow signed should be 0"
            severity error;

        -- TEST 5: Normal addition: 70 + 5 = 75
        S_R <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(70, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(5, 8));
        wait for 10 ns;
        assert unsigned(S) = 75
            report "ERROR TEST 5: 70 + 5 should equal 75"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 5: unsigned overflow should be 0"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 5: signed overflow should be 0"
            severity error;


        -- TEST 6: Normal subtraction: 70 - 5 = 65
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(70, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(5, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 65
            report "ERROR TEST 6: 70 - 5 should equal 65"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 6: carry-out should be 1"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 6: signed overflow should be 0"
            severity error;


        -- TEST 7: Addition with carry: 250 + 250 = 500 (lower 8 bits = 244)
        S_R <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(250, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 244
            report "ERROR TEST 7: 250 + 250 lower 8 bits should equal 244"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 7: unsigned overflow should be 1"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 7: signed overflow should be 0"
            severity error;


        -- TEST 8: Subtraction with borrow: 5 - 70 = -65 (lower 8 bits = 191)
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(5, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(70, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 191
            report "ERROR TEST 8: 5 - 70 lower 8 bits should equal 191"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 8: carry-out should be 0"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 8: signed overflow should be 0"
            severity error;


        -- TEST 9: Signed addition overflow: 127 + 1 = 128
        S_R <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(127, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 8));
        wait for 10 ns;
        assert unsigned(S) = 128
            report "ERROR TEST 9: 127 + 1 should equal 128"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 9: unsigned overflow should be 0"
            severity error;
        assert overflow_signed = '1'
            report "ERROR TEST 9: signed overflow should be 1"
            severity error;


        -- TEST 10: Signed subtraction overflow: 128 - 1 = 127
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(128, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 127
            report "ERROR TEST 10: 128 - 1 should equal 127"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 10: carry-out should be 1"
            severity error;
        assert overflow_signed = '1'
            report "ERROR TEST 10: signed overflow should be 1"
            severity error;


        -- TEST 11: Zero subtraction: 0 - 0 = 0
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 0
            report "ERROR TEST 11: 0 - 0 should equal 0"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 11: carry-out should be 1"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 11: signed overflow should be 0"
            severity error;


        -- TEST 13: Maximum addition: 255 + 255 = 510 (lower 8 bits = 254)
        S_R <= '0';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 254
            report "ERROR TEST 13: 255 + 255 lower 8 bits should equal 254"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 13: unsigned overflow should be 1"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 13: signed overflow should be 0"
            severity error;


        -- TEST 14: Maximum subtraction: 255 - 255 = 0
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(255, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 0
            report "ERROR TEST 14: 255 - 255 should equal 0"
            severity error;
        assert overflow_unsigned = '1'
            report "ERROR TEST 14: carry-out should be 1"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 14: signed overflow should be 0"
            severity error;


        -- TEST 15: Carry-in boundary: 0 - 1 = -1 (lower 8 bits = 255)
        S_R <= '1';
        A <= STD_LOGIC_VECTOR(TO_UNSIGNED(0, 8));
        B <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 8));
        wait for 10 ns;
        assert unsigned(S(7 downto 0)) = 255
            report "ERROR TEST 15: 0 - 1 lower 8 bits should equal 255"
            severity error;
        assert overflow_unsigned = '0'
            report "ERROR TEST 15: carry-out should be 0"
            severity error;
        assert overflow_signed = '0'
            report "ERROR TEST 15: signed overflow should be 0"
            severity error;

        wait;
    end process;
end Behavioral;