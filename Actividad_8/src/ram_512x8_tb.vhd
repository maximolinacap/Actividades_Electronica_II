library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram_512x8_tb is
end entity ram_512x8_tb;

architecture test of ram_512x8_tb is
    signal clk   : std_logic := '0';
    signal we    : std_logic := '0';
    signal waddr : std_logic_vector(8 downto 0) := (others => '0');
    signal wdata : std_logic_vector(7 downto 0) := (others => '0');
    signal raddr : std_logic_vector(8 downto 0) := (others => '0');
    signal rdata : std_logic_vector(7 downto 0);

    constant clk_period : time := 10 ns;

begin
    uut: entity work.ram_512x8
        generic map (
            init_file => "data/ram_init_512x8.hex"
        )
        port map (
            clk   => clk,
            we    => we,
            waddr => waddr,
            wdata => wdata,
            raddr => raddr,
            rdata => rdata
        );

    clk_process: process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    stim_proc: process
    begin
        wait for 15 ns;

        -- Lectura de posiciones cargadas por std.textio
        raddr <= "000000000"; -- Posición 0: A5
        wait for clk_period;
        raddr <= "000000001"; -- Posición 1: 5A
        wait for clk_period;
        raddr <= "000000010"; -- Posición 2: FF
        wait for clk_period;

        -- Escritura en posición 10 (0x00A)
        waddr <= "000001010";
        wdata <= x"BE";
        we    <= '1';
        wait for clk_period;
        we    <= '0';

        -- Leer posición recién escrita
        raddr <= "000001010";
        wait for clk_period * 2;

        wait;
    end process;

end architecture test;
