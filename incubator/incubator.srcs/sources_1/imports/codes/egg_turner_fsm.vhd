library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
 
entity egg_turner_fsm is
  Generic ( CLK_HZ        : integer := 100_000_000;
            STEP_MS       : integer := 50;     
            HOLD_S_NORMAL : integer := 7200;   
            HOLD_S_TEST   : integer := 10 );   
  Port ( clk       : in  STD_LOGIC;
         rst       : in  STD_LOGIC;
         enable    : in  STD_LOGIC;
         test_mode : in  STD_LOGIC;
         angle     : out unsigned (6 downto 0);
         time_left : out STD_LOGIC_VECTOR (15 downto 0);
         at_left   : out STD_LOGIC;
         at_right  : out STD_LOGIC;
         turning   : out STD_LOGIC );
end egg_turner_fsm;
 
architecture Behavioral of egg_turner_fsm is
 
type state_t is (TURN_L, HOLD_L, TURN_R, HOLD_R);
signal state  : state_t := TURN_L;                
signal ang    : integer range 0 to 90 := 45;      
signal remain : integer range 0 to 9999 := 0;     
 
constant STEP_MAX : integer := CLK_HZ / 1000 * STEP_MS;
signal step_cnt  : integer range 0 to STEP_MAX-1 := 0;
signal step_tick : STD_LOGIC := '0';              
signal sec_cnt   : integer range 0 to CLK_HZ-1 := 0;
signal sec_tick  : STD_LOGIC := '0';              
 
constant N : integer := HOLD_S_NORMAL - 1;
constant T : integer := HOLD_S_TEST - 1;
signal d3, d2, d1, d0 : integer range 0 to 9 := 0;  
 
begin
 
-- zamanlayıcı
process(clk)
begin
  if rising_edge(clk) then
    step_tick <= '0';
    sec_tick  <= '0';
    if rst = '1' then
      step_cnt <= 0;
      sec_cnt  <= 0;
    elsif enable = '1' then
      if step_cnt = STEP_MAX-1 then
        step_cnt  <= 0;
        step_tick <= '1';
      else
        step_cnt <= step_cnt + 1;
      end if;
 
      if sec_cnt = CLK_HZ-1 then
        sec_cnt  <= 0;
        sec_tick <= '1';
      else
        sec_cnt <= sec_cnt + 1;
      end if;
    end if;
  end if;
end process;
 
-- state machine
process(clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      state  <= TURN_L;
      ang    <= 45;
      remain <= 0;
    else
      case state is
 
        when TURN_L =>                     -- sola donuyor
          if step_tick = '1' then
            if ang = 0 then
              state <= HOLD_L;
              if test_mode = '1' then
                remain <= T;
              else
                remain <= N;
              end if;
            else
              ang <= ang - 1;
            end if;
          end if;
 
        when HOLD_L =>                     -- solda bekliyor
          if sec_tick = '1' then
            if remain = 0 then
              state <= TURN_R;
            else
              remain <= remain - 1;
            end if;
          end if;
 
        when TURN_R =>                     -- saga donuyor
          if step_tick = '1' then
            if ang = 90 then
              state <= HOLD_R;
              if test_mode = '1' then
                remain <= T;
              else
                remain <= N;
              end if;
            else
              ang <= ang + 1;
            end if;
          end if;
 
        when HOLD_R =>                     -- sagda bekliyor
          if sec_tick = '1' then
            if remain = 0 then
              state <= TURN_L;
            else
              remain <= remain - 1;
            end if;
          end if;
 
      end case;
    end if;
  end if;
end process;
 
-- lcd
process(clk)
begin
  if rising_edge(clk) then
    if state = TURN_L or state = TURN_R then   
      if test_mode = '1' then
        d3 <= T / 1000; d2 <= (T / 100) mod 10; d1 <= (T / 10) mod 10; d0 <= T mod 10;
      else
        d3 <= N / 1000; d2 <= (N / 100) mod 10; d1 <= (N / 10) mod 10; d0 <= N mod 10;
      end if;
    elsif sec_tick = '1' and remain > 0 then   
      if d0 > 0 then
        d0 <= d0 - 1;
      else
        d0 <= 9;
        if d1 > 0 then
          d1 <= d1 - 1;
        else
          d1 <= 9;
          if d2 > 0 then
            d2 <= d2 - 1;
          else
            d2 <= 9;
            d3 <= d3 - 1;
          end if;
        end if;
      end if;
    end if;
  end if;
end process;
 
-- cıkıslar
angle    <= to_unsigned(ang, 7);
at_left  <= '1' when state = HOLD_L else '0';
at_right <= '1' when state = HOLD_R else '0';
turning  <= '1' when state = TURN_L or state = TURN_R else '0';
 
time_left <= std_logic_vector(to_unsigned(d3, 4)) & std_logic_vector(to_unsigned(d2, 4)) &
             std_logic_vector(to_unsigned(d1, 4)) & std_logic_vector(to_unsigned(d0, 4))
             when state = HOLD_L or state = HOLD_R else x"0000";
 
end Behavioral;
 