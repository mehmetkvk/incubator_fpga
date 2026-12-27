library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.charlcd.lcd_text_t;

entity lcd_driver is
  port (
    tick_us : in std_logic;

    data : out std_logic_vector(7 downto 0);
    rs, rw, en : out std_logic;
    driver_busy : out std_logic;

    str_inp : in lcd_text_t;
    str_update : in std_logic;
    reinit : in std_logic
    );
end entity;

architecture rtl of lcd_driver is
  constant LCD_INIT_LEN : integer := 3;
  type t_lcd_init_inst is array (0 to LCD_INIT_LEN) of std_logic_vector(7 downto 0);
  type t_lcd_init_delay is array (0 to LCD_INIT_LEN) of natural range 0 to 2047;

  signal rs_rw : std_logic_vector(0 to 1);

  type t_lcd_driver_state is (LCD_INIT, LCD_STR_COMMIT, LCD_IDLE, LCD_WRITE_DATA);
  signal lcd_state : t_lcd_driver_state := LCD_INIT;
begin

  rs <= rs_rw(0);
  rw <= rs_rw(1);

  driver_busy <= '0' when lcd_state = LCD_IDLE else
                 '1';

   process (tick_us) 
    ------------- LCD WRITE DATA -------------
    variable c_delay : natural range 0 to 2047 := 0; -- At least 2?
    variable lcd_data_commit : std_logic_vector(7 downto 0);
    variable en_tick_sent : std_logic := '0'; -- To delay EN low pulse 1 us
    variable write_state_return : t_lcd_driver_state;

    ---------------- LCD INIT ----------------
    variable init_index : natural range 0 to LCD_INIT_LEN + 1 := 0;
    constant init_inst : t_lcd_init_inst := ("00111100", "00001100", "00000001", "00000110");
    constant init_delay : t_lcd_init_delay := (80, 40, 1600, 80);

    ------------- LCD STR COMMIT -------------
    variable str_idx : natural range 1 to 32 := 1;
    variable addr_sent : boolean := false;
  begin
  if rising_edge(tick_us) then
  case lcd_state is

  when LCD_WRITE_DATA =>
    if c_delay /= 0 then
      c_delay := c_delay - 1;
      data <= lcd_data_commit;
      
      en <= '1';
      if en_tick_sent = '0' then
        en_tick_sent := '1';
      else
        en <= '0';
      end if;
    
    else
      en <= '1';
      en_tick_sent := '0';
      lcd_state <= write_state_return;
    end if;

  when LCD_INIT =>
    if init_index /= LCD_INIT_LEN+1 then
      rs_rw <= "00";
      lcd_data_commit := init_inst(init_index);
      c_delay := init_delay(init_index);
      
      write_state_return := LCD_INIT;
      lcd_state <= LCD_WRITE_DATA;

      init_index := init_index + 1;
    else
      lcd_state <= LCD_STR_COMMIT;
    end if;

  when LCD_STR_COMMIT =>
    c_delay := 50;
    write_state_return := LCD_STR_COMMIT;
    lcd_state <= LCD_WRITE_DATA;

    -- Line wrapping
    if (str_idx = 1 or str_idx = 17) and not addr_sent then
      rs_rw <= "00";
      if str_idx = 1 then
        lcd_data_commit := x"80";  -- start of line 1
      else
        lcd_data_commit := x"C0";  -- start of line 2
      end if;
      addr_sent := true;
    else
      rs_rw <= "10"; -- character mode
      lcd_data_commit := std_logic_vector(to_unsigned(character'pos(str_inp(str_idx)), 8));
      addr_sent := false;

      if str_idx = 32 then
        str_idx := 1;
        write_state_return := LCD_IDLE;  -- after the last byte is written
      else
        str_idx := str_idx + 1;
      end if;
    end if;
    
  when LCD_IDLE =>
    if str_update = '1' then
      lcd_state <= LCD_STR_COMMIT;
    elsif reinit = '1' then
      init_index := 0;
  lcd_state  <= LCD_INIT;
    end if;
  end case;
  end if;
  end process;

end architecture;