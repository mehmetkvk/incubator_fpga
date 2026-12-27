
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity servo_subsystem is
  generic (
    CLK_HZ        : integer := 100_000_000;
    HOLD_S_NORMAL : integer := 7200;
    HOLD_S_TEST   : integer := 10
  );
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;                     
    enable    : in  std_logic;                      
    test_mode : in  std_logic;
    servo_pwm : out std_logic;                      
    time_left : out std_logic_vector(15 downto 0);  
    turning   : out std_logic;                      
    at_left   : out std_logic;
    at_right  : out std_logic
  );
end servo_subsystem;

architecture rtl of servo_subsystem is
  signal angle : unsigned(6 downto 0);
begin
  u_fsm : entity work.egg_turner_fsm
    generic map (CLK_HZ => CLK_HZ, HOLD_S_NORMAL => HOLD_S_NORMAL, HOLD_S_TEST => HOLD_S_TEST)
    port map (
      clk => clk, rst => rst, enable => enable, test_mode => test_mode,
      angle => angle, time_left => time_left,
      at_left => at_left, at_right => at_right, turning => turning
    );

  u_pwm : entity work.servo_pwm_gen
    generic map (CLK_HZ => CLK_HZ)
    port map (clk => clk, rst => rst, angle => angle, pwm_out => servo_pwm);
end rtl;
