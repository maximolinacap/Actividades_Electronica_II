library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity calculadora is
    Port (
        clk          : in  STD_LOGIC;                     
        x            : in  STD_LOGIC_VECTOR(7 downto 0);  
        display : out STD_LOGIC_VECTOR(7 downto 0) 
                            
    );
end entity calculadora;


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


    signal alu_y : std_logic_vector(3 downto 0);
    signal alu_z : std_logic;


    signal x4_q1, x4_q2 : std_logic := '0';
    signal x5_q1, x5_q2 : std_logic := '0';
    signal x6_q1, x6_q2 : std_logic := '0';


    signal pulse_load_A     : std_logic;
    signal pulse_load_B     : std_logic;
    signal pulse_load_A_alu : std_logic;

    signal reg_display : std_logic_vector(3 downto 0);
    signal seg_7 : std_logic_vector(6 downto 0);


begin

    alu_inst: alu
        generic map ( W => 4 )
        port map (
            sel_fn => x(3 downto 0),  -- Selección tomada de los 4 bits 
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


    pulse_load_A     <= x4_q1 and (not x4_q2); 
    pulse_load_B     <= x5_q1 and (not x5_q2); 
    pulse_load_A_alu <= x6_q1 and (not x6_q2); 

    -- 3. Actualización Síncrona de los Registros A y B
    process(clk)
    begin
        if rising_edge(clk) then
            if pulse_load_A = '1' then
                reg_A <= x(3 downto 0);
                end if;
             if pulse_load_A_alu = '1' then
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
            when "0000" => seg_7 <= "0111111"; -- 0
            when "0001" => seg_7 <= "0000110"; -- 1
            when "0010" => seg_7 <= "1011011"; -- 2
            when "0011" => seg_7 <= "1001111"; -- 3
            when "0100" => seg_7 <= "1100110"; -- 4
            when "0101" => seg_7 <= "1101101"; -- 5
            when "0110" => seg_7 <= "1111101"; -- 6
            when "0111" => seg_7 <= "0000111"; -- 7
            when "1000" => seg_7 <= "1111111"; -- 8
            when "1001" => seg_7 <= "1101111"; -- 9
            when "1010" => seg_7 <= "1110111"; -- A
            when "1011" => seg_7 <= "1111100"; -- b
            when "1100" => seg_7 <= "0111001"; -- C
            when "1101" => seg_7 <= "1011110"; -- d
            when "1110" => seg_7 <= "1111001"; -- E
            when "1111" => seg_7 <= "1110001"; -- F
            when others => seg_7 <= "0000000";
        end case;
    end process;

    display <= alu_z & seg_7;
    


end Behavioral;
