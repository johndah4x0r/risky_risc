library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- implementation of a direct-mapped cache
entity inner_cache is
    generic (
        OFFSET_WIDTH : natural := 6;    -- width of offset in bits (determines line width in bytes)
        ADDR_WIDTH : natural := 64;     -- address line width bits
        INDEX_WIDTH : natural := 6     -- width of index in bits (determines line count)
    );

    port (
        clk : in std_ulogic;                                        -- global clock (CLK)
        reset : in std_ulogic;                                      -- reset flag (RES) (may be used to flush the cache)
        addr : in unsigned(ADDR_WIDTH-1 downto 0);                  -- address (ADDR)
        write_enable : in std_ulogic;                               -- write enable (WE)
        present : out std_ulogic;                                   -- present flag (WE = 0)
        data_in : in std_ulogic_vector((2**(OFFSET_WIDTH+3))-1 downto 0);      -- data input (WE = 1)
        data_out : out std_ulogic_vector((2**(OFFSET_WIDTH+3))-1 downto 0)    -- data output (WE = 0)
    );
end entity inner_cache;

architecture behavioral of inner_cache is
    constant LINE_COUNT : natural := 2 ** INDEX_WIDTH;              -- line count
    constant LINE_WIDTH : natural := 2 ** (OFFSET_WIDTH + 3);       -- line width in bits

    -- tag width in bits
    constant TAG_WIDTH : natural := ADDR_WIDTH - (INDEX_WIDTH + OFFSET_WIDTH);

    -- internal storage
    type tags_t is array (0 to LINE_COUNT-1) of unsigned(TAG_WIDTH-1 downto 0);
    type cache_t is array (0 to LINE_COUNT-1) of std_ulogic_vector(LINE_WIDTH-1 downto 0);

    signal tags : tags_t := (others => (others => '0'));
    signal cache : cache_t := (others => (others => '0'));

    -- aliases for tag and index
    alias addr_tag : unsigned(TAG_WIDTH-1 downto 0) is addr(ADDR_WIDTH-1 downto ADDR_WIDTH-TAG_WIDTH);
    alias addr_index : unsigned(INDEX_WIDTH-1 downto 0) is addr(ADDR_WIDTH-TAG_WIDTH-1 downto ADDR_WIDTH-TAG_WIDTH-INDEX_WIDTH);
begin
    process(clk, reset, write_enable)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                tags <= (others => (others => '0'));
                cache <= (others => (others => '0'));
            elsif write_enable = '0' then
                -- perform read, if the cache line is present
                if tags(to_integer(addr_index)) = addr_tag then
                    data_out <= cache(to_integer(addr_index));
                end if;
            elsif write_enable = '1' then
                -- perform in-place overwrite
                -- (that's the cost of direct mapping)
                tags(to_integer(addr_index)) <= addr_tag;
                cache(to_integer(addr_index)) <= data_in;
            end if;
        end if;
    end process;

    -- make presence combinational
    present <= '1' when tags(to_integer(addr_index)) = addr_tag else '0';
end architecture behavioral;
