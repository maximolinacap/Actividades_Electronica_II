library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity calculadora is
    Port (
        clk          : in  STD_LOGIC;                     
        x            : in  STD_LOGIC_VECTOR(7 downto 0);  
        display_7seg : out STD_LOGIC_VECTOR(6 downto 0);  
        display_dp   : out STD_LOGIC                      
    );
end calculadora;


architecture Behavioral of calculadora is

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


    -- Registros internos de almacenamiento
    signal reg_A : std_logic_vector(3 downto 0) := (others => '0');
    signal reg_B : std_logic_vector(3 downto 0) := (others => '0');


    -- Interconexión interna con la ALU
    signal alu_y : std_logic_vector(3 downto 0);
    signal alu_z : std_logic;


    -- Etapas de sincronización para detección de flancos síncronos
    signal x4_q1, x4_q2 : std_logic := '0';
    signal x5_q1, x5_q2 : std_logic := '0';
    signal x6_q1, x6_q2 : std_logic := '0';


    -- Pulsos limpios de un ciclo de reloj
    signal pulse_load_A     : std_logic;
    signal pulse_load_B     : std_logic;
    signal pulse_load_A_alu : std_logic;


    -- Bus de datos hacia el decodificador de display
    signal reg_display : std_logic_vector(3 downto 0);


begin

    alu_inst: alu
        generic map ( W => 4 )
        port map (
            sel_fn => x(3 downto 0),  -- Selección tomada de los 4 bits del panel
            A      => reg_A,
            B      => reg_B,
            Y      => alu_y,
            Z      => alu_z
        );

    process(clk)
    begin
        if rising_edge(clk) then
            x4_q1 <= x(4); x4_q2 <= x4_q1;
            x5_q1 <= x(5); x5_q2 <= x5_q1;
            x6_q1 <= x(6); x6_q2 <= x6_q1;
        end if;
    end process;


    pulse_load_A     <= x4_q1 and (not x4_q2); -- Flanco en x(4) -> Cargar A desde x
    pulse_load_B     <= x5_q1 and (not x5_q2); -- Flanco en x(5) -> Cargar B desde x
    pulse_load_A_alu <= x6_q1 and (not x6_q2); -- Flanco en x(6) -> Cargar A desde ALU (Y)

    -- 3. Actualización Síncrona de los Registros A y B
    process(clk)
    begin
        if rising_edge(clk) then
            if pulse_load_A = '1' then
                reg_A <= x(3 downto 0);
            elsif pulse_load_A_alu = '1' then
                reg_A <= alu_y;
            end if;
            if pulse_load_B = '1' then
                reg_B <= x(3 downto 0);
            end if;
        end if;
    end process;

    reg_display <= reg_A when x(7) = '0' else reg_B;

    process(reg_display)
    begin
        case reg_display is
            when "0000" => display_7seg <= "1111110"; -- 0
            when "0001" => display_7seg <= "0110000"; -- 1
            when "0010" => display_7seg <= "1101101"; -- 2
            when "0011" => display_7seg <= "1111001"; -- 3
            when "0100" => display_7seg <= "0110011"; -- 4
            when "0101" => display_7seg <= "1011011"; -- 5
            when "0110" => display_7seg <= "1011111"; -- 6
            when "0111" => display_7seg <= "1110000"; -- 7
            when "1000" => display_7seg <= "1111111"; -- 8
            when "1001" => display_7seg <= "1110011"; -- 9
            when "1010" => display_7seg <= "1110111"; -- A
            when "1011" => display_7seg <= "0011111"; -- b
            when "1100" => display_7seg <= "1001110"; -- C
            when "1101" => display_7seg <= "0111101"; -- d
            when "1110" => display_7seg <= "1001111"; -- E
            when "1111" => display_7seg <= "1000111"; -- F
            when others => display_7seg <= "0000000";
        end case;
    end process;

    display_dp <= alu_z;


end Behavioral;
