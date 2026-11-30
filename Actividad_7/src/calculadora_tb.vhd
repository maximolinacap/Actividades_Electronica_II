library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity calculadora_tb is

end calculadora_tb;


architecture Behavior of calculadora_tb is 
    component calculadora
        Port (
            clk          : in  STD_LOGIC;
            x            : in  STD_LOGIC_VECTOR(7 downto 0);
            display_7seg : out STD_LOGIC_VECTOR(6 downto 0);
            display_dp   : out STD_LOGIC
        );
    end component;


    -- Señales de estímulo y monitoreo
    signal clk          : std_logic := '0';
    signal x            : std_logic_vector(7 downto 0) := (others => '0');
    signal display_7seg : std_logic_vector(6 downto 0);
    signal display_dp   : std_logic;

    constant CLK_PERIOD : time := 83.33 ns;

begin

    uut: calculadora
        port map (
            clk          => clk,
            x            => x,
            display_7seg => display_7seg,
            display_dp   => display_dp
        );


    -- Generador síncrono de reloj (12 MHz)
    clk_process : process
    begin
        clk <= '0'; wait for CLK_PERIOD/2;
        clk <= '1'; wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        wait for 100 ns;

        -- Paso 1: Cargar A = 3 ("0011")
        x <= "00000011"; wait for 100 ns;
        x(4) <= '1'; wait for 200 ns; -- Pulso en x(4)
        x(4) <= '0'; wait for 200 ns;


        -- Paso 2: Cargar B = 2 ("0010")
        x <= "00000010"; wait for 100 ns;
        x(5) <= '1'; wait for 200 ns; -- Pulso en x(5)
        x(5) <= '0'; wait for 200 ns;


        -- Paso 3: Ejecutar Suma A + B (sel_fn = "0000") -> Guardar en A (A = 5)
        x <= "00000000"; wait for 100 ns;
        x(6) <= '1'; wait for 200 ns; -- Pulso en x(6)
        x(6) <= '0'; wait for 200 ns;


        -- Paso 4: Probar Resta A - B (5 - 2 = 3 -> Guardar en A)
        x <= "00000001"; wait for 100 ns;
        x(6) <= '1'; wait for 200 ns; -- Pulso en x(6)
        x(6) <= '0'; wait for 200 ns;


        -- Paso 5: Operación con resultado Cero: Resta A - A (3 - 3 = 0 -> Z = 1)
        -- Cargar B = 3
        x <= "00000011"; wait for 100 ns;
        x(5) <= '1'; wait for 200 ns;
        x(5) <= '0'; wait for 200 ns;
        -- Ejecutar A - B (3 - 3 = 0)
        x <= "00000001"; wait for 100 ns;
        x(6) <= '1'; wait for 200 ns;
        x(6) <= '0'; wait for 200 ns;


        -- Paso 6: Verificar conmutación del display x(7)
        x(7) <= '0'; wait for 200 ns; -- Muestra A (0, display_dp = '1')
        x(7) <= '1'; wait for 200 ns; -- Muestra B (3, display_dp = '1')


        wait;
    end process;


end Behavior;
