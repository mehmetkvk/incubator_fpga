----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/06/2026 01:21:25 PM
-- Design Name: 
-- Module Name: bulb_pwm - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity bulb_pwm is
    Port ( clk : in STD_LOGIC;
           reset : in std_logic;
           level : in STD_LOGIC_VECTOR (1 downto 0);
           heater_ctrl : out STD_LOGIC);
end bulb_pwm;

architecture Behavioral of bulb_pwm is
    -- 100.000 clock cycle counter
    signal counter    : integer range 0 to 99999:= 0;
    signal duty_limit : integer range 0 to 100000 := 0;

begin

    process(level)
    begin
        case level is
            when "00"   => duty_limit <= 0;       -- OFF (0%)
            when "01"   => duty_limit <= 25000;   -- Low (25%)
            when "10"   => duty_limit <= 60000;   -- Medium (60%)
            when others => duty_limit <= 100000; -- High (100%)
        end case;
     end process; 

process(clk)
begin
    if rising_edge(clk) then
        if counter < 99999 then
            counter <= counter + 1;
        else
            counter <= 0;
        end if;
        
        if counter < duty_limit then
            heater_ctrl <= '1';
        else
            heater_ctrl <=  '0';
        end if;
     end if;
 end process;

end Behavioral;
