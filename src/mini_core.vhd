library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- TODO: implement data lanes, an address line, and
-- an interrupt bus (as one would expect from a CPU)
entity mini_core is
    generic (
        WIDTH : natural := 32;
        N_REG : natural := 8
    );
    port (
        clk, reset : std_ulogic
    );
end entity mini_core;

architecture rtl of mini_core is
    type reg_file_t is array (0 to N_REG-1) of unsigned(WIDTH-1 downto 0);

    signal pc, next_pc : unsigned(WIDTH-1 downto 0);
    signal pc_stride : unsigned(WIDTH-1 downto 0) := x"00000002";
    signal reg_file : reg_file_t := (others => (others => '0'));
    signal f_ready, d_ready, e_ready, r_ready : std_ulogic;
    signal hold_f, hold_d, hold_e, hold_r : std_logic;
    signal branch : std_ulogic := '0';
begin
    general: process(clk, reset)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                hold_f <= '0';
                hold_d <= '0';
                hold_e <= '0';
                hold_r <= '0';
            end if;
        end if;
    end process;

    if_p: process(clk, reset)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                f_ready <= '0';
                pc <= x"FFFFFFF0";
            elsif hold_f = '0' then
                -- TODO: implement an actual fetch
                -- TODO: either fix `pc_stride`, or let it change,
                -- turning the machine into a CISC/VLI core
                pc <= next_pc when branch = '1' else pc + pc_stride;
                f_ready <= '1';
            end if;
        end if;
    end process;

    de_p: process(clk, reset)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                d_ready <= '0'; 
            elsif f_ready = '1' and hold_d = '0' then
                -- TODO: implement control logic
                d_ready <= '1';
            end if;
        end if;
    end process;

    ex_p: process(clk, reset)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                e_ready <= '0';
            elsif d_ready = '1' and hold_e = '0' then
                -- TODO: implement execution logic
                e_ready <= '1';
            end if;
        end if;
    end process;

    reg_p: process(clk, reset)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                r_ready <= '0';
                reg_file <= (others => (others => '0'));
            elsif e_ready = '1' and hold_r = '0' then
                r_ready <= '1';
            end if;
        end if;
    end process;
end architecture rtl;
