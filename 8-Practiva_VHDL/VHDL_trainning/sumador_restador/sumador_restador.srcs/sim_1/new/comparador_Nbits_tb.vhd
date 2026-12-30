library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity comparador_Nbits_tb is end entity;
architecture Behavioral of comparador_Nbits_tb is
begin
    pruebas: for ancho in 4 to 8 generate
        tamanos: if ancho = 4 or ancho = 8 generate
            signal A, B, igual, mayor : std_logic_vector(ancho-1 downto 0) := (others=>'0');
        begin
            DUT: entity work.comparador_Nbits generic map(N => ancho-1)
                port map(A, B, igual, mayor);
            process
            begin
                for i in 0 to 2**ancho-1 loop
                    for j in 0 to 2**ancho-1 loop
                        A <= std_logic_vector(to_unsigned(i,ancho));
                        B <= std_logic_vector(to_unsigned(j,ancho));
                        wait for 10 ns;
                        assert unsigned(igual) = boolean'pos(i=j) and unsigned(mayor) = boolean'pos(i>j)
                            report "FALLO comparador bits=" & integer'image(ancho) &
                                   " A=" & integer'image(i) & " B=" & integer'image(j) severity failure;
                    end loop;
                end loop;
                report "OK comparador " & integer'image(ancho) & " bits";
                wait;
            end process;
        end generate;
    end generate;
end Behavioral;
