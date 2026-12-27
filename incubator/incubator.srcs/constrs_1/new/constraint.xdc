## =============================================================================
## Basys 3 Complete Constraints File - Smart Poultry Incubator (top_incubator)
## =============================================================================

## 100 MHz Sistem Saati
set_property -dict { PACKAGE_PIN W5  IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Butonlar (BTNL = Reset, BTNU/BTND = Hedef Ayari, BTNC = Yumurta/Onay)
set_property -dict { PACKAGE_PIN W19 IOSTANDARD LVCMOS33 } [get_ports reset]
set_property -dict { PACKAGE_PIN T18 IOSTANDARD LVCMOS33 } [get_ports btn_u]
set_property -dict { PACKAGE_PIN U17 IOSTANDARD LVCMOS33 } [get_ports btn_d]
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports btn_c]

## Switch'ler (SW0 = Sicaklik/Nem Modu, SW1 = Sistem Enable, SW2 = Servo Test Modu)
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports sw_mode]
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports sw_enable]
set_property -dict { PACKAGE_PIN W16 IOSTANDARD LVCMOS33 } [get_ports sw_test]

## Basys 3 Dahili Durum LED'leri (LD1 = Servo Donuyor, LD15 = DHT11 Veri Gecerli)
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 } [get_ports servo_turning_led]
set_property -dict { PACKAGE_PIN L1  IOSTANDARD LVCMOS33 } [get_ports valid_led]

## =============================================================================
## Pmod JA: 5V DC Fan ve DHT11 Sensor
## =============================================================================
set_property -dict { PACKAGE_PIN H2  IOSTANDARD LVCMOS33 } [get_ports fan_ctrl] ;# JA9  - 5V DC Fan PWM (L293D IN1A)
set_property -dict { PACKAGE_PIN G3  IOSTANDARD LVCMOS33 } [get_ports dht_data] ;# JA10 - DHT11 Data (Harici pull-up)

## =============================================================================
## Pmod JXADC: Isitici ve Nemlendirici Ampuller (1k Direnc -> NPN Base)
## =============================================================================
set_property -dict { PACKAGE_PIN J3  IOSTANDARD LVCMOS33 } [get_ports heater_ctrl] ;# JXADC1 (Pin 1) - Sicaklik Ampulu PWM
set_property -dict { PACKAGE_PIN K3  IOSTANDARD LVCMOS33 } [get_ports hum_ctrl]    ;# JXADC7 (Pin 7) - Nemlendirici Ampulu PWM

## =============================================================================
## Pmod JB + JC1/JC7: 16x2 Karakter LCD (8-Bit Paralel, RW Fiziksel GND)
## =============================================================================
set_property -dict { PACKAGE_PIN A14 IOSTANDARD LVCMOS33 } [get_ports lcd_rs]        ;# JB1  - RS
set_property -dict { PACKAGE_PIN A15 IOSTANDARD LVCMOS33 } [get_ports lcd_e]         ;# JB7  - E

set_property -dict { PACKAGE_PIN A17 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[0]}] ;# JB8  - D0
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[1]}] ;# JB9  - D1
set_property -dict { PACKAGE_PIN B15 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[2]}] ;# JB3  - D2
set_property -dict { PACKAGE_PIN A16 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[3]}] ;# JB2  - D3
set_property -dict { PACKAGE_PIN B16 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[4]}] ;# JB4  - D4
set_property -dict { PACKAGE_PIN C16 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[5]}] ;# JB10 - D5
set_property -dict { PACKAGE_PIN K17 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[6]}] ;# JC1  - D6
set_property -dict { PACKAGE_PIN L17 IOSTANDARD LVCMOS33 } [get_ports {lcd_data[7]}] ;# JC7  - D7

## =============================================================================
## Pmod JC: Durum LED'leri, Servo Motor ve Alarm Buzzer
## =============================================================================
set_property -dict { PACKAGE_PIN M18 IOSTANDARD LVCMOS33 } [get_ports led_green]  ;# JC2 - Yesil LED (Normal)
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports led_yellow] ;# JC3 - Sari LED (Uyari)
set_property -dict { PACKAGE_PIN P18 IOSTANDARD LVCMOS33 } [get_ports servo_pwm]  ;# JC4 - Yumurta Cevirme Servosu
set_property -dict { PACKAGE_PIN M19 IOSTANDARD LVCMOS33 } [get_ports led_red]    ;# JC8 - Mavi/Mor LED (Kritik)
set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } [get_ports buzzer]     ;# JC9 - Alarm Buzzer

## =============================================================================
## Basys 3 Yapilandirma Voltaj Ayarlari (Bitstream DRC Uyarilarini Onler)
## =============================================================================
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]