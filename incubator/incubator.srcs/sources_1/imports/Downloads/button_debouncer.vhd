
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity button_debouncer is
    generic (
        MAX_COUNT : integer := 1000000  -- 100 MHz saatte 10 ms bekleme
    );
    port (
        CLK       : in  std_logic;
        RESET     : in  std_logic;
        BTN_IN    : in  std_logic;
        BTN_PULSE : out std_logic
    );
end button_debouncer;

-- architecture
architecture behavioral of button_debouncer is

    -- Ara sinyaller (intermediate signals)
    signal sync_0    : std_logic := '0';
    signal sync_1    : std_logic := '0';
    signal count     : integer range 0 to MAX_COUNT := 0;
    signal btn_clean : std_logic := '0';
    signal btn_prev  : std_logic := '0';

begin

    ------------------------------------------------------------------
    -- 1. Asama: 2 Flip-Flop Senkronizasyonu
    ------------------------------------------------------------------
    sync_proc: process (CLK, RESET)
    begin
        if (RESET = '1') then
            sync_0 <= '0';
            sync_1 <= '0';
        elsif (rising_edge(CLK)) then
            sync_0 <= BTN_IN;
            sync_1 <= sync_0;
        end if;
    end process sync_proc;

    ------------------------------------------------------------------
    -- 2. Asama: Debounce Sayaci
    ------------------------------------------------------------------
    debounce_proc: process (CLK, RESET)
    begin
        if (RESET = '1') then
            count     <= 0;
            btn_clean <= '0';
        elsif (rising_edge(CLK)) then
            if (sync_1 /= btn_clean) then
                if (count < MAX_COUNT) then
                    count <= count + 1;
                else
                    btn_clean <= sync_1;
                    count     <= 0;
                end if;
            else
                count <= 0;
            end if;
        end if;
    end process debounce_proc;

    ------------------------------------------------------------------
    -- 3. Asama: Kenar Algilama icin Onceki Degeri Saklama
    ------------------------------------------------------------------
    edge_proc: process (CLK, RESET)
    begin
        if (RESET = '1') then
            btn_prev <= '0';
        elsif (rising_edge(CLK)) then
            btn_prev <= btn_clean;
        end if;
    end process edge_proc;

    ------------------------------------------------------------------
    -- Cikis Atamasi (Concurrent Signal Assignment)
    ------------------------------------------------------------------
    BTN_PULSE <= btn_clean and (not btn_prev);

end behavioral;
