library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- implementation of a register file
entity reg_file is
    generic (
        ADDR_WIDTH : natural := 4;      -- address line width in bits
        LINE_WIDTH : natural := 64      -- register width in bits
    );

    port (
        clk : in std_ulogic;                                        -- global clock (CLK)
        reset : in std_ulogic;                                      -- reset flag (RES) (may be used to clear the file)
        addr : in unsigned(ADDR_WIDTH-1 downto 0);                  -- address (ADDR)
        write_enable : in std_ulogic;                               -- write enable (WE)
        data_in : in std_ulogic_vector(LINE_WIDTH-1 downto 0);      -- data input (WE = 1)
        data_out : out std_ulogic_vector(LINE_WIDTH-1 downto 0)     -- data output (WE = 0)
    );
end entity reg_file;

architecture behavioral of reg_file is
    constant LINE_COUNT : natural := 2 ** ADDR_WIDTH;

    -- internal storage
    type regf_t is array (0 to LINE_COUNT-1) of std_ulogic_vector(LINE_WIDTH-1 downto 0);
    signal regf : regf_t := (others => (others => '0'));
begin
    process(clk, reset, write_enable)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                regf <= (others => (others => '0'));
            elsif write_enable = '1' then
                -- perform write
                regf(to_integer(addr)) <= data_in;
            end if;
        end if;
    end process;

    -- implement write-through
    data_out <= data_in when write_enable = '1' else regf(to_integer(addr));
end architecture behavioral;
