library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sumador_restador_Nbits_overflow is
    Generic (N : integer);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0); B : in STD_LOGIC_VECTOR (N downto 0); S_R : in STD_LOGIC;
           S : out STD_LOGIC_VECTOR (N+1 downto 0); overflow_unsigned : out STD_LOGIC; overflow_signed : out STD_LOGIC);
end sumador_restador_Nbits_overflow;

architecture Behavioral of sumador_restador_Nbits_overflow is
component sumador_Nbits_BrentKung
    Generic (N : integer);  -- N = numero de bits - 1
    Port ( A : in STD_LOGIC_VECTOR (N downto 0); B : in STD_LOGIC_VECTOR (N downto 0); C_in : in STD_LOGIC;
           S : out STD_LOGIC_VECTOR (N+1 downto 0); C_out : out STD_LOGIC);
end component;

signal A_int, B_int : STD_LOGIC_VECTOR (N downto 0);
signal S_int : STD_LOGIC_VECTOR (N+1 downto 0);
signal S_R_int : STD_LOGIC;
signal overflow_suma, overflow_resta : STD_LOGIC;

begin
    SUM: sumador_Nbits_BrentKung
        generic map (N => N)
        port map (A=>A_int, B=>B_int, C_in =>S_R_int, S=>S_int, C_out=>overflow_unsigned);

    -- Conexion Entradas
    S_R_int <= S_R;
    A_int <= A;
    GEN_B: for i in 0 to N generate
        B_int(i) <= S_R_int xor B(i);
    end generate;
    -- Conexion Salidas
    S <= S_int;
    -- Deteccion overflow signed
    overflow_suma <= '1' when (A(N) = B(N)) and (S_int (N) /= B(N)) else '0';
    overflow_resta <= '1' when (A(N) /= B(N)) and (S_int (N) /= A(N)) else '0';
    overflow_signed <= '1' when (overflow_suma='1' and S_R='0') or (overflow_resta='1' and S_R='1') else '0';
end Behavioral;