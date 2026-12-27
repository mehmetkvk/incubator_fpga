
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


use IEEE.NUMERIC_STD.ALL;

entity servo_pwm_gen is
   Generic ( CLK_HZ : integer := 100_000_000 );
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           angle : in unsigned (6 downto 0);
           pwm_out : out STD_LOGIC);
end servo_pwm_gen;

architecture Behavioral of servo_pwm_gen is

constant PERIOD    : integer := CLK_HZ / 50;        -- 20 ms
constant MIN_PULSE : integer := CLK_HZ / 1000;    -- 1 ms
constant STEP      : integer := CLK_HZ / 90_000;      -- 1 derece
constant MID_PULSE : integer := MIN_PULSE + 45 * STEP;
signal cnt : integer range 0 to PERIOD-1 := 0;
signal pulse : integer range 0 to PERIOD := 150_000;

begin

process(clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      cnt <= 0;
       pulse <= MID_PULSE;   
    elsif cnt = PERIOD-1 then
      cnt <= 0;
      if angle > 90 then
       pulse <= MIN_PULSE + 90 * STEP;
      else
      pulse <= MIN_PULSE + to_integer(angle) * STEP;
      end if;
    else
      cnt <= cnt + 1;
    end if;
  end if;
end process;

pwm_out <= '1' when (rst = '0' and cnt < pulse) else '0';

end Behavioral;
