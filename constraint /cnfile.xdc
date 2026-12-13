## --- CLOCK (100MHz) ---
set_property PACKAGE_PIN W5 [get_ports clk_in1_0]							
	set_property IOSTANDARD LVCMOS33 [get_ports clk_in1_0]
	create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk_in1_0]

## --- SYSTEM RESET (Orta Buton) ---
set_property PACKAGE_PIN U18 [get_ports reset_0]						
	set_property IOSTANDARD LVCMOS33 [get_ports reset_0]

## --- SWITCH (S/O Seçimi) ---
set_property PACKAGE_PIN V17 [get_ports sw_s_or_o_0]					
	set_property IOSTANDARD LVCMOS33 [get_ports sw_s_or_o_0]

## --- PMOD JA (Breadboard - Butonlar ve Buzzer) ---
# JA1
set_property PACKAGE_PIN J1 [get_ports btn_u_0]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_u_0]
#	set_property PULLUP TRUE [get_ports btn_u_0]
# JA2
set_property PACKAGE_PIN L2 [get_ports btn_d_0]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_d_0]
#	set_property PULLUP TRUE [get_ports btn_d_0]
# JA3
set_property PACKAGE_PIN J2 [get_ports btn_l_0]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_l_0]
#	set_property PULLUP TRUE [get_ports btn_l_0]
# JA9
set_property PACKAGE_PIN H2 [get_ports btn_r_0]					
	set_property IOSTANDARD LVCMOS33 [get_ports btn_r_0]
#	set_property PULLUP TRUE [get_ports btn_r_0]
# JA7
set_property PACKAGE_PIN H1 [get_ports btn_center_0]				
	set_property IOSTANDARD LVCMOS33 [get_ports btn_center_0]
#	set_property PULLUP TRUE [get_ports btn_center_0]
# JA8
set_property PACKAGE_PIN K2 [get_ports buzzer_0]					
	set_property IOSTANDARD LVCMOS33 [get_ports buzzer_0]

## --- VGA OUTPUTS ---
# RED
set_property PACKAGE_PIN G19 [get_ports {vga_red_0[0]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_red_0[0]}]
set_property PACKAGE_PIN H19 [get_ports {vga_red_0[1]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_red_0[1]}]
set_property PACKAGE_PIN J19 [get_ports {vga_red_0[2]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_red_0[2]}]
set_property PACKAGE_PIN N19 [get_ports {vga_red_0[3]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_red_0[3]}]

# GREEN
set_property PACKAGE_PIN J17 [get_ports {vga_green_0[0]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_green_0[0]}]
set_property PACKAGE_PIN H17 [get_ports {vga_green_0[1]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_green_0[1]}]
set_property PACKAGE_PIN G17 [get_ports {vga_green_0[2]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_green_0[2]}]
set_property PACKAGE_PIN D17 [get_ports {vga_green_0[3]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_green_0[3]}]

# BLUE
set_property PACKAGE_PIN N18 [get_ports {vga_blue_0[0]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue_0[0]}]
set_property PACKAGE_PIN L18 [get_ports {vga_blue_0[1]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue_0[1]}]
set_property PACKAGE_PIN K18 [get_ports {vga_blue_0[2]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue_0[2]}]
set_property PACKAGE_PIN J18 [get_ports {vga_blue_0[3]}]				
	set_property IOSTANDARD LVCMOS33 [get_ports {vga_blue_0[3]}]

# SYNC
set_property PACKAGE_PIN P19 [get_ports hsync_0]						
	set_property IOSTANDARD LVCMOS33 [get_ports hsync_0]
set_property PACKAGE_PIN R19 [get_ports vsync_0]						
	set_property IOSTANDARD LVCMOS33 [get_ports vsync_0]
	
#locked
set_property PACKAGE_PIN L1 [get_ports locked_0]
    set_property IOSTANDARD LVCMOS33 [get_ports locked_0]
    
set_property PACKAGE_PIN U16 [get_ports {led_output_0[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led_output_0[0]}]
set_property PACKAGE_PIN E19 [get_ports {led_output_0[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led_output_0[1]}]
set_property PACKAGE_PIN U19 [get_ports {led_output_0[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led_output_0[2]}]
set_property PACKAGE_PIN W18 [get_ports {led_output_0[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led_output_0[3]}]
