library IEEE;
use IEEE.std_logic_1164.all;

entity fan_pwm is
    generic (
        MAX_COUNT : integer := 4999  -- 100 MHz'de 20 kHz PWM (5000 cevrim)
    );
    port (
        CLK      : in  std_logic;
        RESET    : in  std_logic;
        LEVEL    : in  std_logic_vector (1 downto 0);
        FAN_CTRL : out std_logic
    );
end fan_pwm;

architecture behavioral of fan_pwm is
    signal counter    : integer range 0 to MAX_COUNT := 0;
    signal duty_limit : integer range 0 to (MAX_COUNT + 1) := 0;
begin

    duty_proc: process (LEVEL)
    begin
        case LEVEL is
            when "00"   => duty_limit <= 0;                        -- %0  (Kapali)
            when "01"   => duty_limit <= (MAX_COUNT + 1) / 2;      -- %50 (Dusuk - kalkis icin guvenli)
            when "10"   => duty_limit <= ((MAX_COUNT + 1) * 3) / 4;-- %75 (Orta)
            when others => duty_limit <= MAX_COUNT + 1;            -- %100 (Tam hiz)
        end case;
    end process duty_proc;

    pwm_proc: process (CLK, RESET)
    begin
        if (RESET = '1') then
            counter  <= 0;
            FAN_CTRL <= '0';
        elsif (rising_edge(CLK)) then
            if (counter < MAX_COUNT) then
                counter <= counter + 1;
            else
                counter <= 0;
            end if;

            if (counter < duty_limit) then
                FAN_CTRL <= '1';
            else
                FAN_CTRL <= '0';
            end if;
        end if;
    end process pwm_proc;

end behavioral;
