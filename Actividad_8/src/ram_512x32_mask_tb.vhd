library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram_512x32_mask_tb is
end entity ram_512x32_mask_tb;

architecture test of ram_512x32_mask_tb is
    signal clk       : std_logic := '0';
    signal we        : std_logic := '0';
    signal byte_mask : std_logic_vector(3 downto 0) := "0000";
    signal waddr     : std_logic_vector(8 downto 0) := (others => '0');
    signal wdata     : std_logic_vector(31 downto 0) := (others => '0');
    signal raddr     : std_logic_vector(8 downto 0) := (others => '0');
    signal rdata     : std_logic_vector(31 downto 0);

    constant clk_period : time := 10 ns;

begin
    uut: entity work.ram_512x32_mask
        generic map (
            init_file => "data/ram_init_512x32.hex"
        )
        port map (
            clk       => clk,
            we        => we,
            byte_mask => byte_mask,
            waddr     => waddr,
            wdata     => wdata,
            raddr     => raddr,
            rdata     => rdata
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

        -- Leer valor inicial en pos 0 (12345678)
        raddr <= "000000000";
        wait for clk_period;

        -- Modificar solo el byte 0 y byte 2 (byte_mask = "0101") con valor 0xFFFFFFFF
        -- Resultado esperado en pos 0: 12FF56FF
        waddr     <= "000000000";
        wdata     <= x"FFFFFFFF";
        byte_mask <= "0101";
        we        <= '1';
        wait for clk_period;
        we        <= '0';

        -- Leer posición 0 para verificar enmascaramiento
        raddr <= "000000000";
        wait for clk_period * 2;

        wait;
    end process;

end architecture test;
