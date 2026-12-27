
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity input_sync is
  Generic ( CLK_HZ      : integer := 100_000_000;
            DEBOUNCE_MS : integer := 10 );
  Port ( clk      : in  STD_LOGIC;
         async_in : in  STD_LOGIC;    
         sync_out : out STD_LOGIC );  
end input_sync;

architecture Behavioral of input_sync is

constant DB_MAX : integer := CLK_HZ / 1000 * DEBOUNCE_MS;
signal ff1, ff2 : STD_LOGIC := '0';   
signal stable   : STD_LOGIC := '0';   
signal cnt      : integer range 0 to DB_MAX := 0;

begin

process(clk)
begin
  if rising_edge(clk) then
    ff1 <= async_in;
    ff2 <= ff1;

    if ff2 = stable then        
      cnt <= 0;
    elsif cnt = DB_MAX then     
      stable <= ff2;
      cnt    <= 0;
    else                        
      cnt <= cnt + 1;
    end if;
  end if;
end process;

sync_out <= stable;

end Behavioral;

