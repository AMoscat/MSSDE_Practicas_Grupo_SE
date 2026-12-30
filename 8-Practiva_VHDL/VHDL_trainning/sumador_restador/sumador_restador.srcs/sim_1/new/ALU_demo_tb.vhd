library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU_demo_tb is end entity;
architecture sim of ALU_demo_tb is
  signal A,B,S8 : std_logic_vector(7 downto 0);
  signal S4, Selector : std_logic_vector(3 downto 0);
begin
  cuatro: entity work.ALU_Nbits generic map(4) port map(A(3 downto 0),B(3 downto 0),Selector,S4);
  ocho: entity work.ALU_Nbits generic map(8) port map(A,B,Selector,S8);
  process
  begin
    A <= x"07";
    B <= x"03";
    for k in 0 to 15 loop
      Selector <= std_logic_vector(to_unsigned(k,4));
      wait for 10 ns;
    end loop;
    wait;
  end process;
end architecture;

