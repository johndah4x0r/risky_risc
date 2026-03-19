library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity mini_risc is
    port (
        clk, reset : std_ulogic
    );
end entity mini_risc;

architecture behavioral of mini_risc is
begin
    inner: entity work.mini_core(rtl)
        generic map (
            WIDTH => 32,
            N_REG => 8
        )

        port map (
            clk => clk,
            reset => reset
        );
end architecture behavioral;