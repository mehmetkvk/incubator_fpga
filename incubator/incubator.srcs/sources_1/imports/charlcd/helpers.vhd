library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clockdiv is
    generic (
        constant DIV_COUNT : integer
    );
    port (
        clk : in std_logic;
        tick_out : out std_logic
    );

end entity;

architecture rtl of clockdiv is
    signal c_div : natural range 0 to DIV_COUNT-1;
begin
  process (clk) begin
    if rising_edge(clk) then
      if c_div = DIV_COUNT-1 then
        c_div <= 0;
        tick_out <= '1';
      else
        c_div <= c_div + 1;
        tick_out <= '0';
      end if;
    end if;
  end process;
end architecture;