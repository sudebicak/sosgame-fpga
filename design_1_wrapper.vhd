--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
--Date        : Sat May  2 01:09:37 2026
--Host        : Sude-hp running 64-bit major release  (build 9200)
--Command     : generate_target design_1_wrapper.bd
--Design      : design_1_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity design_1_wrapper is
  port (
    btn_center_0 : in STD_LOGIC;
    btn_d_0 : in STD_LOGIC;
    btn_l_0 : in STD_LOGIC;
    btn_r_0 : in STD_LOGIC;
    btn_u_0 : in STD_LOGIC;
    buzzer_0 : out STD_LOGIC;
    clk_in1_0 : in STD_LOGIC;
    hsync_0 : out STD_LOGIC;
    led_output_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    locked_0 : out STD_LOGIC;
    reset_0 : in STD_LOGIC;
    sw_s_or_o_0 : in STD_LOGIC;
    vga_blue_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    vga_green_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    vga_red_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    vsync_0 : out STD_LOGIC
  );
end design_1_wrapper;

architecture STRUCTURE of design_1_wrapper is
  component design_1 is
  port (
    clk_in1_0 : in STD_LOGIC;
    buzzer_0 : out STD_LOGIC;
    btn_u_0 : in STD_LOGIC;
    btn_d_0 : in STD_LOGIC;
    btn_l_0 : in STD_LOGIC;
    btn_r_0 : in STD_LOGIC;
    btn_center_0 : in STD_LOGIC;
    sw_s_or_o_0 : in STD_LOGIC;
    hsync_0 : out STD_LOGIC;
    vsync_0 : out STD_LOGIC;
    vga_red_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    vga_green_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    vga_blue_0 : out STD_LOGIC_VECTOR ( 3 downto 0 );
    reset_0 : in STD_LOGIC;
    locked_0 : out STD_LOGIC;
    led_output_0 : out STD_LOGIC_VECTOR ( 3 downto 0 )
  );
  end component design_1;
begin
design_1_i: component design_1
     port map (
      btn_center_0 => btn_center_0,
      btn_d_0 => btn_d_0,
      btn_l_0 => btn_l_0,
      btn_r_0 => btn_r_0,
      btn_u_0 => btn_u_0,
      buzzer_0 => buzzer_0,
      clk_in1_0 => clk_in1_0,
      hsync_0 => hsync_0,
      led_output_0(3 downto 0) => led_output_0(3 downto 0),
      locked_0 => locked_0,
      reset_0 => reset_0,
      sw_s_or_o_0 => sw_s_or_o_0,
      vga_blue_0(3 downto 0) => vga_blue_0(3 downto 0),
      vga_green_0(3 downto 0) => vga_green_0(3 downto 0),
      vga_red_0(3 downto 0) => vga_red_0(3 downto 0),
      vsync_0 => vsync_0
    );
end STRUCTURE;
