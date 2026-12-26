library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use ieee.std_logic_textio.all;

entity ram_512x32_mask is
    generic (
        constant init_file  : string  := "data/ram_init_512x32.hex";
        constant addr_width : natural := 9;
        constant data_width : natural := 32
    );
    port (
        clk       : in  std_logic;
        we        : in  std_logic;
        byte_mask : in  std_logic_vector(3 downto 0);
        waddr     : in  std_logic_vector(addr_width - 1 downto 0);
        wdata     : in  std_logic_vector(data_width - 1 downto 0);
        raddr     : in  std_logic_vector(addr_width - 1 downto 0);
        rdata     : out std_logic_vector(data_width - 1 downto 0)
    );
end entity ram_512x32_mask;

architecture behave of ram_512x32_mask is
    type mem_type is array (0 to (2**addr_width) - 1) of std_logic_vector(data_width - 1 downto 0);

    impure function init_ram return mem_type is
        file ram_file         : text;
        variable ram_data     : mem_type := (others => (others => '0'));
        variable line_content : line;
        variable addr_index   : integer := 0;
        variable valid        : boolean;
        variable status       : file_open_status;
    begin
        if init_file /= "" then
            file_open(status, ram_file, init_file, read_mode);
            if status = open_ok then
                while not endfile(ram_file) and addr_index < (2**addr_width) loop
                    readline(ram_file, line_content);
                    hread(line_content, ram_data(addr_index), valid);
                    if valid then
                        addr_index := addr_index + 1;
                    end if;
                end loop;
                file_close(ram_file);
            end if;
        end if;
        return ram_data;
    end function;

    signal mem : mem_type := init_ram;

begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                for i in 0 to 3 loop
                    if byte_mask(i) = '1' then
                        mem(to_integer(unsigned(waddr)))(8*i+7 downto 8*i) <= wdata(8*i+7 downto 8*i);
                    end if;
                end loop;
            end if;
            rdata <= mem(to_integer(unsigned(raddr)));
        end if;
    end process;

end architecture behave;
