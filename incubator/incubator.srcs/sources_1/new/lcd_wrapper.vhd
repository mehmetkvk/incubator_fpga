library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.charlcd.all;

entity incubator_lcd_wrapper is
    Port (
        clk        : in  std_logic;  -- 100 MHz
        rst        : in  std_logic;
        temp_cur   : in  std_logic_vector(7 downto 0);
        hum_cur    : in  std_logic_vector(7 downto 0);
        temp_set   : in  integer range 25 to 42;
        hum_set    : in  integer range 35 to 75;
        servo_time : in  std_logic_vector(15 downto 0);
        sys_enable : in  std_logic;
        data_valid : in  std_logic;
        alarm_sev  : in  integer range 0 to 2;
        -- Fiziksel LCD cikislari (RW donanimda GND'ye bagli)
        lcd_rs     : out std_logic;
        lcd_e      : out std_logic;
        lcd_data   : out std_logic_vector(7 downto 0)
    );
end incubator_lcd_wrapper;

architecture Behavioral of incubator_lcd_wrapper is

    signal w_tick_us    : std_logic := '0';
    signal w_str_inp    : lcd_text_t := "T:--/37C H:--/55S:OFF  EGG:0000s";
    signal w_str_update : std_logic := '0';
    signal w_busy       : std_logic;

    signal refresh_cnt  : integer range 0 to 10_000_000 := 0;

    function to_digit(d : integer) return character is
    begin
        case d mod 10 is
            when 0      => return '0';
            when 1      => return '1';
            when 2      => return '2';
            when 3      => return '3';
            when 4      => return '4';
            when 5      => return '5';
            when 6      => return '6';
            when 7      => return '7';
            when 8      => return '8';
            when others => return '9';
        end case;
    end function;

begin

    -- 1) 100 MHz sistem saatinden 1 us tick uret (helpers.vhd)
    u_tick : entity work.clockdiv
        generic map (
            DIV_COUNT => 100
        )
        port map (
            clk      => clk,
            tick_out => w_tick_us
        );

    -- 2) Senin LCD surucun (lcd_driver.vhd)
    u_core : entity work.lcd_driver
        port map (
            tick_us     => w_tick_us,
            data        => lcd_data,
            rs          => lcd_rs,
            rw          => open,     -- RW fiziksel olarak GND'ye bagli
            en          => lcd_e,
            driver_busy => w_busy,
            str_inp     => w_str_inp,
            str_update  => w_str_update,
            reinit      => rst
        );

    -- 3) 100 ms'de bir metni hazirla ve 5 us boyunca str_update='1' tut
    process(clk)
        variable t_raw  : integer range 0 to 255;
        variable h_raw  : integer range 0 to 255;
        variable t_val  : integer range 0 to 99;
        variable h_val  : integer range 0 to 99;
        variable l1     : string(1 to 16);
        variable l2     : string(1 to 16);
        variable st_str : string(1 to 4);
    begin
        if rising_edge(clk) then
            if rst = '1' then
                refresh_cnt  <= 0;
                w_str_update <= '0';
            else
                if refresh_cnt = 0 then
                    t_raw := to_integer(unsigned(temp_cur));
                    if t_raw > 99 then t_val := 99; else t_val := t_raw; end if;

                    h_raw := to_integer(unsigned(hum_cur));
                    if h_raw > 99 then h_val := 99; else h_val := h_raw; end if;

                    -- 1. Satir: "T:37/37C H:55/55"
                    l1 := "T:" &
                          to_digit(t_val / 10)    & to_digit(t_val mod 10)    & "/" &
                          to_digit(temp_set / 10) & to_digit(temp_set mod 10) & "C H:" &
                          to_digit(h_val / 10)    & to_digit(h_val mod 10)    & "/" &
                          to_digit(hum_set / 10)  & to_digit(hum_set mod 10);

                    -- Durum metni (4 karakter)
                    if sys_enable = '0' then
                        st_str := "OFF ";
                    elsif data_valid = '0' then
                        st_str := "ERR!";
                    elsif alarm_sev = 0 then
                        st_str := "OK  ";
                    elsif alarm_sev = 1 then
                        st_str := "WARN";
                    else
                        st_str := "CRIT";
                    end if;

                    -- 2. Satir: "S:OK   EGG:7199s"
                    l2 := "S:" & st_str & " EGG:" &
                          to_digit(to_integer(unsigned(servo_time(15 downto 12)))) &
                          to_digit(to_integer(unsigned(servo_time(11 downto 8))))  &
                          to_digit(to_integer(unsigned(servo_time(7 downto 4))))   &
                          to_digit(to_integer(unsigned(servo_time(3 downto 0))))   & "s";

                    w_str_inp <= lcd_format(l1, l2);
                end if;

                -- String oturduktan sonra 5 us boyunca str_update='1' tut (1 us tick_us kacirmasin)
                if refresh_cnt >= 10 and refresh_cnt < 510 then
                    w_str_update <= '1';
                else
                    w_str_update <= '0';
                end if;

                if refresh_cnt = 10_000_000 then
                    refresh_cnt <= 0;
                else
                    refresh_cnt <= refresh_cnt + 1;
                end if;
            end if;
        end if;
    end process;

end Behavioral;