library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU_Nbits is
    generic (N : positive := 8); -- ancho real de palabra
    port (A, B : in std_logic_vector(N-1 downto 0);
          Selector : in std_logic_vector(3 downto 0);
          S : out std_logic_vector(N-1 downto 0));
end ALU_Nbits;

architecture Behavioral of ALU_Nbits is
    subtype palabra is std_logic_vector(N-1 downto 0);
    constant uno : palabra := std_logic_vector(to_unsigned(1,N));
    signal b_suma, b_mult, cociente, resto, logica, igual, mayor : palabra;
    signal suma : std_logic_vector(N downto 0);
    signal producto : std_logic_vector(2*N-1 downto 0);
begin
    -- Incremento y decremento usan 1. Para el cuadrado multiplicamos A por A.
    b_suma <= uno when Selector="0110" or Selector="0111" else B;
    b_mult <= A when Selector="0101" else B;

    -- Los bloques del grupo reciben el indice superior como generico.
    sr: entity work.sumador_restador_Nbits_overflow generic map(N-1)
        port map(A, b_suma, Selector(0), suma, open, open);
    mul: entity work.multiplicador_Nbits generic map(N-1)
        port map(A, b_mult, producto);
    divi: entity work.divisor_Nbits generic map(N-1)
        port map(A, B, cociente, resto);
    ul: entity work.operaciones_logicas_Nbits generic map(N-1)
        port map(A, B, Selector(1 downto 0), logica);
    cmp: entity work.comparador_Nbits generic map(N-1)
        port map(A, B, igual, mayor);

    -- Multiplexor de salida. Se conservan los N bits bajos.
    with Selector select S <=
        suma(N-1 downto 0) when "0000" | "0001" | "0110" | "0111",
        producto(N-1 downto 0) when "0010" | "0101",
        cociente when "0011",
        resto when "0100",
        logica when "1000" | "1001" | "1010" | "1011",
        igual when "1100",
        mayor when "1101",
        A when "1110",
        (others=>'0') when others;
end Behavioral;
