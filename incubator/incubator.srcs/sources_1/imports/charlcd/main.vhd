library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package charlcd is
    subtype lcd_text_t is string(1 to 32);

    function lcd_format(line1 : string; line2 : string) return lcd_text_t;

    component lcd_driver is
        port (
            tick_us : in std_logic;

            data : out std_logic_vector(7 downto 0);
            rs, rw, en : out std_logic;

            str_inp : in lcd_text_t;
            str_update : in std_logic;
            reinit : in std_logic
        );
    end component;

    component clockdiv is
        generic (
            constant DIV_COUNT : integer
        );
        port (
            clk : in std_logic;
            tick_out : out std_logic
        );
    end component;
end package charlcd;


package body charlcd is
  function lcd_format(line1 : string; line2 : string) return lcd_text_t is
    variable ret : string(1 to 32) := (others => ' ');
  begin
    ret(1 to line1'length) := line1;
    ret(17 to 16 + line2'length) := line2;
    return ret;
  end function;
end package body;