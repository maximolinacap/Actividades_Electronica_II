library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is 
    generic ( 
        W : integer := 4                                   -- Ancho de palabra parametrizado (4 bits ) 
    ); 
    port (
        sel_fn : in STD_LOGIC_VECTOR(3 downto 0);
        A      : in STD_LOGIC_VECTOR(W-1 downto 0);
        B      : in STD_LOGIC_VECTOR(W-1 downto 0);  
        Y      : out STD_LOGIC_VECTOR(W-1 downto 0);
        Z      : out STD_LOGIC 
    ); 
end alu;

architecture Behavioral of alu is                                     -- Señal interna para almacenar el resultado intermedio
    signal res_internal : std_logic_vector(W-1 downto 0);
begin

    process(sel_fn, A, B)
        variable shift_amt : integer range 0 to 2**W-1;
        variable val_y     : std_logic_vector(W-1 downto 0);
    begin
                                                           -- Cantidad de posiciones a desplazar dada por el valor numérico del operando B
        shift_amt := to_integer(unsigned(B));

        case sel_fn is
             
            when "0000" =>                                           -- 0000: Suma binaria (A + B)
                val_y := std_logic_vector(signed(A) + signed(B));
                                                            
            when "0001" =>                                           -- 0001: Resta binaria (A - B)
                val_y := std_logic_vector(signed(A) - signed(B));
            
            when "0010" | "0011" =>                                  -- 001-: Desplazamiento lógico a la izquierda (A &lt;&lt; B)
                if shift_amt < W then
                   val_y := std_logic_vector(shift_left(unsigned(A),shift_amt));
                else
                   val_y := (others=> '0');
                end if;

            when "0100" | "0101" =>                                  -- 010-: Comparación menor que con signo (Complemento a 2)
                val_y := (others => '0');
                if signed(A) < signed(B) then
                    val_y(0) := '1';
                end if;
            
            when "0110" | "0111" =>                                  -- 011-: Comparación menor que sin signo (Binario natural)
                val_y := (others => '0');
                if unsigned(A) < unsigned(B) then
                    val_y(0) := '1';
                end if;
            
            when "1000" | "1001" =>                                 -- 100-: Operación lógica XOR bit a bit
                val_y := A xor B;

            when "1010" =>                                          -- 1010: Desplazamiento lógico a la derecha (A >> B)
                if shift_amt < W then
                    val_y := std_logic_vector(shift_right(unsigned(A), shift_amt));
                else
                    val_y := (others => '0');
                end if;
            
            when "1011" =>                                         -- 1011: Desplazamiento aritmético a la derecha (A >> B con extensión de signo)
                if shift_amt < W then
                    val_y := std_logic_vector(shift_right(signed(A), shift_amt));
                else
                    if A(W-1) = '1' then
                        val_y := (others => '1');
                    else
                        val_y := (others => '0');
                    end if;
                end if;
            
            when "1100" | "1101" =>                               -- 110-: Operación lógica OR bit a bit
                val_y := A or B;

            when "1110" | "1111" =>                               -- 111-: Operación lógica AND bit a bit
                val_y := A and B;

            when others =>
                val_y := (others => '0');
        end case;

        

        res_internal <= val_y;
    end process;

    -- Asignación de la salida de datos
    Y <= res_internal;

    -- Evaluación de la bandera de cero Z
    Z <= '1' when unsigned(res_internal) = 0 else '0';

end Behavioral;


            




            

            

