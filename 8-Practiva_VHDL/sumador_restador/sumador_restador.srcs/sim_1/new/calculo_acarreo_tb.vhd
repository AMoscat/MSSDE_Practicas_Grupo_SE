library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Verificacion exhaustiva independiente de los ejemplos de clase.
entity verifica_calculo_acarreo is
    generic(w : positive);
end entity;
architecture sim of verifica_calculo_acarreo is
    constant m : positive := 2**w;
    subtype palabra is std_logic_vector(w-1 downto 0);
    signal g, p, c, a, b : palabra := (others=>'0');
    signal sel : std_logic_vector(1 downto 0) := "00";
    function flag(valor : boolean) return std_logic is
    begin
        if valor then return '1'; else return '0'; end if;
    end function;
begin
    g <= a and b;
    p <= a xor b;
    unidad: entity work.calculo_acarreo generic map(w-1) port map(g,p,sel(0),c);
    process
        variable limite : integer;
        variable esperado : palabra;
    begin
        for i in 0 to m-1 loop
            for j in 0 to m-1 loop
                a <= std_logic_vector(to_unsigned(i,w));
                b <= std_logic_vector(to_unsigned(j,w));
                for k in 0 to 1 loop
                    sel <= std_logic_vector(to_unsigned(k,2));
                    wait for 10 ns;
                    for bitpos in 0 to w-1 loop
                        limite := 2**(bitpos+1);
                        esperado(bitpos) := flag((i mod limite)+(j mod limite)+k >= limite);
                    end loop;
                    assert c=esperado
                        report "FALLO calculo_acarreo bits=" & integer'image(w)
                            & " A=" & integer'image(i) & " B=" & integer'image(j) & " sel=" & integer'image(k)
                        severity failure;
                end loop;
            end loop;
        end loop;
        report "OK calculo_acarreo bits=" & integer'image(w);
        wait;
    end process;
end architecture;


----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.11.2026 20:27:32
-- Design Name: 
-- Module Name: calculo_acarreo_tb - Behavioral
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

entity calculo_acarreo_tb is
--  Port ( );
end calculo_acarreo_tb;

architecture Behavioral of calculo_acarreo_tb is

begin
    cuatro: entity work.verifica_calculo_acarreo generic map(4);
    ocho: entity work.verifica_calculo_acarreo generic map(8);

end Behavioral;
