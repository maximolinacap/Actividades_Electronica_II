library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity alu_tb is
    -- Entidad vacía para simulación
end alu_tb;


architecture Behavior of alu_tb is

    constant W_TB : integer := 4;

    -- Declaración del componente ALU a probar (DUT)
    component alu
        generic ( W : integer := 4 );
        port (
            sel_fn : in  STD_LOGIC_VECTOR(3 downto 0);
            A      : in  STD_LOGIC_VECTOR(W-1 downto 0);
            B      : in  STD_LOGIC_VECTOR(W-1 downto 0);
            Y      : out STD_LOGIC_VECTOR(W-1 downto 0);
            Z      : out STD_LOGIC
        );
    end component;


    -- Señales locales de estímulo
    signal sel_fn : std_logic_vector(3 downto 0) := "0000";
    signal A, B   : std_logic_vector(W_TB-1 downto 0) := (others => '0');


    -- Señales locales de respuesta
    signal Y      : std_logic_vector(W_TB-1 downto 0);
    signal Z      : std_logic;


begin


    -- Instanciación del dispositivo bajo prueba (DUT)
    uut: alu
        generic map ( W => W_TB )
        port map (
            sel_fn => sel_fn,
            A      => A,
            B      => B,
            Y      => Y,
            Z      => Z
        );


    -- Proceso de generación de estímulos temporales
    stim_proc: process
    begin
        -- Caso 1: Suma (3 + 2 = 5 -> "0101"), Z = 0
        sel_fn <= "0000"; A <= "0011"; B <= "0010";
        wait for 20 ns;


        -- Caso 2: Resta con resultado cero (5 - 5 = 0 -> "0000"), Z = 1
        sel_fn <= "0001"; A <= "0101"; B <= "0101";
        wait for 20 ns;


        -- Caso 3: Desplazamiento lógico a la izquierda ("0011" << 1 = "0110")
        sel_fn <= "0010"; A <= "0011"; B <= "0001";
        wait for 20 ns;


        -- Caso 4: Comparación con signo (-2 < 3 -> Verdadero = "0001")
        sel_fn <= "0100"; A <= "1110"; B <= "0011";
        wait for 20 ns;


        -- Caso 5: Comparación sin signo (14 < 3 -> Falso = "0000"), Z = 1
        sel_fn <= "0110"; A <= "1110"; B <= "0011";
        wait for 20 ns;


        -- Caso 6: Operación lógica XOR ("1010" xor "1100" = "0110")
        sel_fn <= "1000"; A <= "1010"; B <= "1100";
        wait for 20 ns;


        -- Caso 7: Desplazamiento aritmético derecha ("1000" >> 1 = "1100")
        sel_fn <= "1011"; A <= "1000"; B <= "0001";
        wait for 20 ns;


        -- Caso 8: Operación AND con resultado nulo ("1010" and "0101" = "0000"), Z = 1
        sel_fn <= "1110"; A <= "1010"; B <= "0101";
        wait for 20 ns;


        wait;
    end process;


end Behavior;
