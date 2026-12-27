library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity buzzer_ctrl is
    Generic (
        -- Buzzer 5V/3.3V verince kendi otuyorsa (aktif) true,
        -- sinyal verince otuyorsa (pasif) false birak
        IS_ACTIVE_BUZZER : boolean := false
    );
    Port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        alarm_sev  : in  integer range 0 to 2; -- 0: Kapali, 1: Uyari, 2: Kritik
        buzzer_out : out std_logic
    );
end buzzer_ctrl;

architecture Behavioral of buzzer_ctrl is
    signal beep_cnt  : integer range 0 to 50_000_000 := 0;
    signal tone_cnt  : integer range 0 to 50_000     := 0;
    signal beep_gate : std_logic := '1';
    signal tone_wave : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' or alarm_sev = 0 then
                beep_cnt   <= 0;
                tone_cnt   <= 0;
                beep_gate  <= '1'; -- Alarm basladigi an ilk bip hemen calsin
                tone_wave  <= '0';
                buzzer_out <= '0';
            else
                -- 1) Bip araligi: Uyari = 1 Hz (yavas), Kritik = 4 Hz (hizli)
                if alarm_sev = 1 then
                    if beep_cnt >= 49_999_999 then
                        beep_cnt  <= 0;
                        beep_gate <= not beep_gate;
                    else
                        beep_cnt <= beep_cnt + 1;
                    end if;
                else
                    if beep_cnt >= 12_499_999 then
                        beep_cnt  <= 0;
                        beep_gate <= not beep_gate;
                    else
                        beep_cnt <= beep_cnt + 1;
                    end if;
                end if;

                -- 2) Ses tonu (Pasif buzzer icin: Uyari = 1 kHz, Kritik = 2.5 kHz)
                if alarm_sev = 1 then
                    if tone_cnt >= 49_999 then
                        tone_cnt  <= 0;
                        tone_wave <= not tone_wave;
                    else
                        tone_cnt <= tone_cnt + 1;
                    end if;
                else
                    if tone_cnt >= 19_999 then
                        tone_cnt  <= 0;
                        tone_wave <= not tone_wave;
                    else
                        tone_cnt <= tone_cnt + 1;
                    end if;
                end if;

                -- 3) Cikis secimi
                if IS_ACTIVE_BUZZER then
                    buzzer_out <= beep_gate;
                else
                    buzzer_out <= beep_gate and tone_wave;
                end if;
            end if;
        end if;
    end process;

end Behavioral;