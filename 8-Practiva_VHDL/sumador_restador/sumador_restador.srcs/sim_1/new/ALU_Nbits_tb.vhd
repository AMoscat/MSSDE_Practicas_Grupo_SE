library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_prueba is
  generic(N : positive);
end entity;
architecture sim of alu_prueba is
  subtype palabra is std_logic_vector(N-1 downto 0);
  signal x,y,s : palabra := (others=>'0');
  signal op : std_logic_vector(3 downto 0) := (others=>'0');
  function vec(v : integer) return palabra is
  begin
    return std_logic_vector(to_unsigned(v mod (2**N),N));
  end;
begin
  dut: entity work.ALU_Nbits generic map(N) port map(x,y,op,s);
  process
    variable esperado : palabra;
    variable q,r : natural;
  begin
    for i in 0 to 2**N-1 loop
      for j in 0 to 2**N-1 loop
        x <= vec(i);
        y <= vec(j);
        q := 0;
        r := 0;
        if j/=0 then
          q := i/j;
          r := i mod j;
        end if;
        for k in 0 to 15 loop
          op <= std_logic_vector(to_unsigned(k,4));
          wait for 10 ns;
          case k is
            when 0 => esperado := vec(i+j);
            when 1 => esperado := vec(i-j);
            when 2 => esperado := vec(i*j);
            when 3 => esperado := vec(q);
            when 4 => esperado := vec(r);
            when 5 => esperado := vec(i*i);
            when 6 => esperado := vec(i+1);
            when 7 => esperado := vec(i-1);
            when 8 => esperado := x and y;
            when 9 => esperado := x or y;
            when 10 => esperado := x xor y;
            when 11 => esperado := not x;
            when 12 => esperado := vec(boolean'pos(i=j));
            when 13 => esperado := vec(boolean'pos(i>j));
            when 14 => esperado := x;
            when 15 => esperado := vec(0);
            when others => null;
          end case;
          assert s=esperado
            report "FALLO alu N=" & integer'image(N) & " A=" & integer'image(i)
              & " B=" & integer'image(j) & " op=" & integer'image(k) severity failure;
        end loop;
      end loop;
    end loop;
    report "OK alu N=" & integer'image(N);
    wait;
  end process;
end architecture;

entity ALU_Nbits_tb is end entity;
architecture sim of ALU_Nbits_tb is
begin
  cuatro: entity work.alu_prueba generic map(4);
  ocho: entity work.alu_prueba generic map(8);
end architecture;

