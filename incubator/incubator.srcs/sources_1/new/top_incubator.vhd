library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_incubator is
    Port (
        clk         : in    std_logic;  
        reset       : in    std_logic;  
      
        btn_u       : in    std_logic;  
        btn_d       : in    std_logic;  
        btn_c       : in    std_logic;  
        sw_mode     : in    std_logic;  
        sw_enable   : in    std_logic;  
        -- Sensor
        dht_data    : inout std_logic;  
        -- Cikislar
        heater_ctrl : out   std_logic;  
        fan_ctrl    : out   std_logic;  
        valid_led   : out   std_logic;  
        
       
        sw_test           : in  std_logic; 
        servo_pwm         : out std_logic; 
        servo_turning_led : out std_logic; 
        
        
        led_green         : out std_logic;  
        led_yellow        : out std_logic;  
        led_red           : out std_logic;  
 
        buzzer            : out std_logic;  
       
        hum_ctrl          : out std_logic;                
       
        lcd_rs            : out std_logic;                 
        lcd_e             : out std_logic;                 
        lcd_data          : out std_logic_vector(7 downto 0)
        
    );
end top_incubator;

architecture Behavioral of top_incubator is

 
    signal w_temp        : std_logic_vector(7 downto 0);
    signal w_hum         : std_logic_vector(7 downto 0);
    signal w_data_valid  : std_logic;

    
    signal w_temp_up     : std_logic;
    signal w_temp_down   : std_logic;
    signal w_turn_egg    : std_logic;  
    signal w_mode_sync   : std_logic;
    signal w_enable_sync : std_logic;

   
    signal target_temp    : integer range 25 to 42 := 37; 
    signal w_heater_level : std_logic_vector(1 downto 0) := "00";
    signal w_fan_level    : std_logic_vector(1 downto 0) := "00";
    
   
    signal w_test_sync     : std_logic;
    signal w_servo_time    : std_logic_vector(15 downto 0);

    signal w_alarm_sev : integer range 0 to 2 := 0;
    
   
    signal target_hum  : integer range 35 to 75 := 55;   
    signal w_hum_level : std_logic_vector(1 downto 0) := "00";
begin

 
    u_dht : entity work.dht
        port map (
            clk         => clk,
            reset       => reset,
            dht_data    => dht_data,
            humidity    => w_hum,
            temperature => w_temp,
            data_valid  => w_data_valid
        );

    valid_led <= w_data_valid;

  
    u_input : entity work.input_handler
        port map (
            CLK             => clk,
            RESET           => reset,
            BTN_U           => btn_u,
            BTN_D           => btn_d,
            BTN_C           => btn_c,
            SW_MODE         => sw_mode,
            SW_ENABLE       => sw_enable,
            TEMP_UP_PULSE   => w_temp_up,
            TEMP_DOWN_PULSE => w_temp_down,
            TURN_EGG_PULSE  => w_turn_egg,
            MODE_SYNC       => w_mode_sync,
            ENABLE_SYNC     => w_enable_sync
        );

 
    ctrl_proc : process(clk)
        variable t_cur   : integer range 0 to 255;
        variable h_cur   : integer range 0 to 255;
        variable t_sev   : integer range 0 to 2;
        variable h_sev   : integer range 0 to 2;
        variable max_sev : integer range 0 to 2;
    begin
        if rising_edge(clk) then
            if reset = '1' then
                target_temp    <= 37;
                target_hum     <= 55;
                w_heater_level <= "00";
                w_fan_level    <= "00";
                w_hum_level    <= "00";
                w_alarm_sev    <= 0;
                led_green      <= '0';
                led_yellow     <= '0';
                led_red        <= '0';
            else
              
                if w_mode_sync = '0' then
                    if w_temp_up = '1' and target_temp < 42 then
                        target_temp <= target_temp + 1;
                    elsif w_temp_down = '1' and target_temp > 25 then
                        target_temp <= target_temp - 1;
                    end if;
                else
                    if w_temp_up = '1' and target_hum < 75 then
                        target_hum <= target_hum + 1;
                    elsif w_temp_down = '1' and target_hum > 35 then
                        target_hum <= target_hum - 1;
                    end if;
                end if;

               
                if w_enable_sync = '0' then
                    w_heater_level <= "00";
                    w_fan_level    <= "00";
                    w_hum_level    <= "00";
                    w_alarm_sev    <= 0;
                    led_green      <= '0';
                    led_yellow     <= '0';
                    led_red        <= '0';

                
                elsif w_data_valid = '0' then
                    w_heater_level <= "00";
                    w_fan_level    <= "00"; 
                    w_hum_level    <= "00"; 
                    w_alarm_sev    <= 2;    
                    led_green      <= '0';
                    led_yellow     <= '0';
                    led_red        <= '1';  
                    
                else
                    t_cur := to_integer(unsigned(w_temp));
                    h_cur := to_integer(unsigned(w_hum));

                    
                    if t_cur <= (target_temp - 7) then      
                        w_heater_level <= "11";
                        w_fan_level    <= "00";
                        t_sev          := 2;
                    elsif t_cur <= (target_temp - 2) then   
                        w_heater_level <= "10";
                        w_fan_level    <= "00";
                        t_sev          := 1;
                    elsif t_cur <= (target_temp + 1) then   
                        w_heater_level <= "01";
                        w_fan_level    <= "00";
                        t_sev          := 0;
                    elsif t_cur < (target_temp + 3) then     
                        w_heater_level <= "00";
                        w_fan_level    <= "10";
                        t_sev          := 1;
                    else                                     
                        w_heater_level <= "00";
                        w_fan_level    <= "11";
                        t_sev          := 2;
                    end if;

                    
                    if h_cur < (target_hum - 20) then       
                        w_hum_level <= "11";                 
                        h_sev       := 2;                    
                    elsif h_cur < (target_hum - 5) then      
                        w_hum_level <= "10";                
                        h_sev       := 1;                    
                    elsif h_cur <= (target_hum + 5) then    
                        w_hum_level <= "00";                
                        h_sev       := 0;                   
                    else                                     
                        w_hum_level <= "00";                 
                        h_sev       := 1;                    
                    end if;

                   
                    if t_sev >= h_sev then
                        max_sev := t_sev;
                    else
                        max_sev := h_sev;
                    end if;

                    w_alarm_sev <= max_sev;

                   
                    case max_sev is
                        when 0 =>
                            led_green  <= '1';
                            led_yellow <= '0';
                            led_red    <= '0';
                        when 1 =>
                            led_green  <= '0';
                            led_yellow <= '1';
                            led_red    <= '0';
                        when others =>
                            led_green  <= '0';
                            led_yellow <= '0';
                            led_red    <= '1';
                    end case;
                end if;
            end if;
        end if;
    end process;
   
    u_bulb_pwm : entity work.bulb_pwm
        port map (
            CLK         => clk,
            RESET       => reset,
            LEVEL       => w_heater_level,
            HEATER_CTRL => heater_ctrl
        );

    
    u_fan_pwm : entity work.fan_pwm
        port map (
            CLK      => clk,
            RESET    => reset,
            LEVEL    => w_fan_level,
            FAN_CTRL => fan_ctrl
        );
        
   
    u_test_sync : entity work.input_sync
        port map (
            clk      => clk,
            async_in => sw_test,
            sync_out => w_test_sync
        );

   
    u_servo : entity work.servo_subsystem
        port map (
            clk       => clk,
            rst       => reset,
            enable    => w_enable_sync,    
            test_mode => w_test_sync,      
            servo_pwm => servo_pwm,         
            time_left => w_servo_time,      
            turning   => servo_turning_led, 
            at_left   => open,
            at_right  => open
        );
        
     
    u_buzzer : entity work.buzzer_ctrl
        generic map (
            IS_ACTIVE_BUZZER => true 
        )
        port map (
            clk        => clk,
            rst        => reset,
            alarm_sev  => w_alarm_sev,
            buzzer_out => buzzer
        );
    
    u_hum_pwm : entity work.bulb_pwm
        port map (
            CLK         => clk,
            RESET       => reset,
            LEVEL       => w_hum_level,
            HEATER_CTRL => hum_ctrl
        );
        
  
    u_lcd : entity work.incubator_lcd_wrapper
        port map (
            clk        => clk,
            rst        => reset,
            temp_cur   => w_temp,
            hum_cur    => w_hum,
            temp_set   => target_temp,
            hum_set    => target_hum,
            servo_time => w_servo_time,
            sys_enable => w_enable_sync,
            data_valid => w_data_valid,
            alarm_sev  => w_alarm_sev,
            lcd_rs     => lcd_rs,
            lcd_e      => lcd_e,
            lcd_data   => lcd_data
        );

end Behavioral;