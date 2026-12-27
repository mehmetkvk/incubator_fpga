library IEEE;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dht is 
port (
clk : in std_logic;
reset : in std_logic;
dht_data : inout std_logic;
humidity : out std_logic_vector(7 downto 0);
temperature  : out std_logic_vector(7 downto 0);
data_valid : out std_logic
);

end entity;

architecture behavioral of dht is
signal dht_low : std_logic := '0';
signal dht_in : std_logic;

signal uScount : integer range 0 to 99 :=0;
signal tick_uS : std_logic := '0';

signal dht_sync1 : std_logic :='1';
signal dht_sync2 : std_logic := '1';


type state_type is (

S_bekle,
S_ilk0,
s_ilkbirak,
S_birak,
S_yukselt,
S_lowBit,
S_highBit,
S_checkSum

);


signal state : state_type := s_bekle;

signal us_Counter : integer range 0 to 2_000_000 := 0;

signal data_buffer : std_logic_vector(39 downto 0) := (others => '0');
signal bit_index : integer range 0 to 39 := 39; 



begin 
dht_data <= '0' when dht_low = '1' else 'Z' ;
dht_in <= dht_data;



process (clk) 
begin 
    if rising_edge(clk) then
        if reset = '1' then
             usCount <= 0;
             tick_us <= '0';
      else  
         if uscount =99 then
            uscount <= 0;
            tick_us<='1';
      else
         uscount <= usCount +1;
         tick_us <= '0';
     
     end if;
    end if;
  end if;
 end process;
 
 process (clk) 
 begin 
 if rising_edge(clk) then 
    if reset = '1' then
        dht_sync1 <= '1';
        dht_sync2 <= '1'; 
    else 
        dht_sync1 <= dht_in; 
        dht_sync2 <= dht_sync1;
        
      end if;
     end if;
   end process;
   
  process (clk) 
     variable v_checksum: unsigned (7 downto 0);
  
    begin
    if rising_edge(clk) then
        if reset = '1' then 
            state <= s_bekle;
            dht_low <= '0';
            us_counter <= 0;
            bit_index <= 39;
            data_buffer <= (others => '0');
            humidity <= (others => '0');
            temperature <= (others => '0');
            data_valid <= '0';
            
          else 
                case state is 
                    
                    when S_bekle => 
                    dht_low <= '0';
                     if tick_us = '1' then 
                        if us_counter >= 2_000_000 then --2s 
                        us_counter <= 0;
                        dht_low <= '1';
                        state <= S_ilk0;
                        else 
                        us_counter<= us_counter +1 ;
                        end if;
                     end if;
                      
                     when S_ilk0 =>
                        dht_low <= '1';
                        
                        if tick_us = '1' then
                            if us_counter >= 20_000 then --20ms
                                us_counter <= 0;
                                dht_low <= '0';
                                state <= S_ilkbirak;
                                else 
                                us_counter <= us_counter+1;
                                
                                end if ;
                              end if;
                              
                     when S_ilkbirak =>
                        dht_low <= '0';
                        if us_counter >= 10 and dht_sync2 = '0' then 
                            us_counter <=0;
                            state <= s_birak;
                        
                        elsif tick_us = '1' then 
                            if us_counter >=  100 then -- timeout
                            us_counter <= 0;
                            data_valid <= '0';
                            state <= S_bekle;
                            else 
                            us_counter <= us_counter +1 ;
                            end if;
                          end if;
                            
                        when S_birak => 
                        
                        if dht_sync2 = '1' then
                            us_counter <= 0;
                            state <= s_yukselt;
                        elsif tick_us = '1' then
                        if us_counter >= 150 then -- timeout 
                           us_counter <= 0;
                           data_valid <= '0';
                           state<= s_bekle;
                        else
                        us_counter <= us_counter+1;
                        end if;
                      end if;
                     
                     when S_yukselt => 
                      if dht_sync2 = '0' then
                      us_counter <=0;
                      bit_index <= 39;
                      data_buffer <= (others => '0');
                      state <= s_lowbit;
                      
                      elsif tick_us = '1' then
                        if us_counter >= 150 then 
                            us_counter <= 0;
                            data_valid <= '0';
                            state <= s_bekle;
                            
                            else 
                            us_counter <= us_counter+1;
                            end if;
                        end if;
                      
                      when S_lowbit =>
                      if dht_sync2 = '1' then
                        us_counter <= 0;
                        data_valid <= '0';
                        state <= s_highbit;
                        
                        elsif tick_us = '1' then 
                            if us_counter >= 150 then 
                                us_counter <= 0;
                                state <=s_bekle;
                                else 
                                us_counter <= us_counter+1;
                                end if;
                              end if;
                        
                       when s_highbit =>
                        if dht_sync2 = '0' then
                            if us_counter >= 50 then 
                            data_buffer(bit_index) <= '1';
                            else
                            data_buffer (bit_index) <= '0';
                            end if;
                            
                            us_counter <= 0 ;
                             if bit_index = 0 then
                             state <= s_checksum;
                             
                             else 
                             bit_index <= bit_index-1;
                             state <= s_lowbit;
                             end if;
                             
                             elsif tick_us = '1' then 
                                if us_counter >= 150 then 
                                     us_counter <= 0;
                                     data_valid <= '0';
                                     state <= s_bekle;
                                else 
                                    us_counter <= us_counter +1;
                                    end if ;
                                 end if;
                            
                            when s_checkSum =>
                              v_checksum :=  unsigned (data_buffer(39 downto 32)) + 
                                               unsigned (data_buffer (31 downto 24)) +
                                               unsigned (data_buffer (23 downto 16)) + 
                                               unsigned (data_buffer (15 downto 8));
                           if v_checksum = unsigned (data_buffer (7 downto 0)) then 
                           humidity <= data_buffer (39 downto 32);
                           temperature <= data_buffer (23 downto 16);
                           data_valid <= '1';
                           else
                            data_valid <= '0';
                            end if;
                            
                            us_counter <=0;
                            state <= s_bekle ;
                            
                            when others =>
                            state <= s_bekle;
                            us_counter <= 0;
                            dht_low <= '0';
                            
                            
                    end case;
                    
                    end if;
                end if;
            end process;                                             
   end behavioral;
   
   
   
   