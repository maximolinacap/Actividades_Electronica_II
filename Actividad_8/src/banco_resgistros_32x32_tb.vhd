library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity banco_registros_32x32_tb is
end entity banco_registros_32x32_tb;

architecture test of banco_registros_32x32_tb is
    signal clk    : std_logic := '0';
    signal we     : std_logic := '0';
    signal waddr  : std_logic_vector(4 downto 0) := (others => '0');
    signal wdata  : std_logic_vector(31 downto 0) := (others => '0');
    signal raddr1 : std_logic_vector(4 downto 0) := (others => '0');
    signal rdata1 : std_logic_vector(31 downto 0);
    signal raddr2 : std_logic_vector(4 downto 0) := (others => '0');
    signal rdata2 : std_logic_vector(31 downto 0);

    constant clk_period : time := 10 ns;

begin
    uut: entity work.banco_registros_32x32
        generic map (
            init_file => "data/regs_init_32x32.hex"
        )
        port map (
            clk    => clk,
            we     => we,
            waddr  => waddr,
            wdata  => wdata,
            raddr1 => raddr1,
            rdata1 => rdata1,
            raddr2 => raddr2,
            rdata2 => rdata2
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

        -- Lectura simultánea en 2 registros distintos
        raddr1 <= "00001"; -- R1 -> 0x00000001
        raddr2 <= "00010"; -- R2 -> 0x00000002
        wait for clk_period;

        -- Escritura en R5
        waddr <= "00101";
        wdata <= x"12345678";
        we    <= '1';
        wait for clk_period;
        we    <= '0';

        -- Leer R5 desde el puerto 1
        raddr1 <= "00101";
        wait for clk_period * 2;

        wait;
    end process;

end architecture test;
