## Arty A7-35T - bin2bcd (MicroBlaze + UART)
## Ten port phai trung voi design_1_wrapper.v

## Clock 100 MHz
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports { sys_clock }];
## Clocking Wizard da tu rang buoc clock. Chi bo dau # neu khong dung Clocking Wizard.
# create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { sys_clock }];

## Nut RESET (muc thap)
set_property -dict { PACKAGE_PIN C2  IOSTANDARD LVCMOS33 } [get_ports { reset }];

## USB-UART
set_property -dict { PACKAGE_PIN A9  IOSTANDARD LVCMOS33 } [get_ports { usb_uart_rxd }]; # PC -> FPGA
set_property -dict { PACKAGE_PIN D10 IOSTANDARD LVCMOS33 } [get_ports { usb_uart_txd }]; # FPGA -> PC

## Cau hinh
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
