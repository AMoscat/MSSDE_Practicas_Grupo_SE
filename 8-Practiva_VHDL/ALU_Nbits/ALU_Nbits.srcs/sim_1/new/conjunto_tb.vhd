entity conjunto_tb is end entity;
architecture sim of conjunto_tb is
begin
    prueba_generador_GP: entity work.generador_GP_tb;
    prueba_calculo_acarreo: entity work.calculo_acarreo_tb;
    prueba_sumador_Nbits_BrentKung: entity work.sumador_Nbits_BrentKung_tb;
    prueba_sumador_restador_Nbits_overflow: entity work.sumador_restador_Nbits_overflow_tb;
    prueba_multiplicador_Nbits: entity work.multiplicador_Nbits_tb;
    prueba_divisor_Nbits: entity work.divisor_Nbits_tb;
    prueba_operaciones_logicas_Nbits: entity work.operaciones_logicas_Nbits_tb;
    prueba_comparador_Nbits: entity work.comparador_Nbits_tb;
    prueba_ALU_Nbits: entity work.ALU_Nbits_tb;
end architecture;
