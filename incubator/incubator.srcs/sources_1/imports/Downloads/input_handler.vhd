library IEEE;
use IEEE.std_logic_1164.all;

entity input_handler is
    generic (
        MAX_COUNT : integer := 1000000  -- 100 MHz'de 10 ms debounce
    );
    port (
        CLK             : in  std_logic;
        RESET           : in  std_logic;
        -- Fiziksel Basys 3 girisleri
        BTN_U           : in  std_logic;
        BTN_D           : in  std_logic;
        BTN_C           : in  std_logic;
        SW_MODE         : in  std_logic;  -- sw(0): 0 = Oto, 1 = Manuel
        SW_ENABLE       : in  std_logic;  -- sw(1): 0 = Kapali, 1 = Aktif
        -- Diger modullere gidecek temiz cikislar
        TEMP_UP_PULSE   : out std_logic;
        TEMP_DOWN_PULSE : out std_logic;
        TURN_EGG_PULSE  : out std_logic;
        MODE_SYNC       : out std_logic;
        ENABLE_SYNC     : out std_logic
    );
end input_handler;

architecture behavioral of input_handler is

    component button_debouncer is
        generic (
            MAX_COUNT : integer := 1000000
        );
        port (
            CLK       : in  std_logic;
            RESET     : in  std_logic;
            BTN_IN    : in  std_logic;
            BTN_PULSE : out std_logic
        );
    end component;

    -- Switch senkronizasyon flip-floplari
    signal mode_sync_0   : std_logic := '0';
    signal mode_sync_1   : std_logic := '0';
    signal enable_sync_0 : std_logic := '0';
    signal enable_sync_1 : std_logic := '0';

begin

    -- 1. Yukari butonu (Hedef sicaklik artir)
    deb_up: button_debouncer
        generic map (
            MAX_COUNT => MAX_COUNT
        )
        port map (
            CLK       => CLK,
            RESET     => RESET,
            BTN_IN    => BTN_U,
            BTN_PULSE => TEMP_UP_PULSE
        );

    -- 2. Asagi butonu (Hedef sicaklik azalt)
    deb_down: button_debouncer
        generic map (
            MAX_COUNT => MAX_COUNT
        )
        port map (
            CLK       => CLK,
            RESET     => RESET,
            BTN_IN    => BTN_D,
            BTN_PULSE => TEMP_DOWN_PULSE
        );

    -- 3. Orta butonu (Yumurta cevirme / onay)
    deb_center: button_debouncer
        generic map (
            MAX_COUNT => MAX_COUNT
        )
        port map (
            CLK       => CLK,
            RESET     => RESET,
            BTN_IN    => BTN_C,
            BTN_PULSE => TURN_EGG_PULSE
        );

    -- 4. Switch'ler icin 2-FF senkronizasyon
    sw_sync_proc: process (CLK, RESET)
    begin
        if (RESET = '1') then
            mode_sync_0   <= '0';
            mode_sync_1   <= '0';
            enable_sync_0 <= '0';
            enable_sync_1 <= '0';
        elsif (rising_edge(CLK)) then
            mode_sync_0   <= SW_MODE;
            mode_sync_1   <= mode_sync_0;
            enable_sync_0 <= SW_ENABLE;
            enable_sync_1 <= enable_sync_0;
        end if;
    end process sw_sync_proc;

    MODE_SYNC   <= mode_sync_1;
    ENABLE_SYNC <= enable_sync_1;

end behavioral;
