----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.04.2026 12:06:56
-- Design Name: 
-- Module Name: vgasync - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_sync is
    Port (
        clk_25MHz   : in  STD_LOGIC;
        reset       : in  STD_LOGIC;
        hsync       : out STD_LOGIC;
        vsync       : out STD_LOGIC;
        video_on    : out STD_LOGIC;
        pixel_x     : out std_logic_vector(9 downto 0); -- 10 bit
        pixel_y     : out std_logic_vector(9 downto 0)  -- 10 bit
    );
end vga_sync;

architecture Behavioral of vga_sync is
    signal h_cnt, v_cnt : integer := 0;
begin
    process(clk_25MHz) 
    begin
        if rising_edge(clk_25MHz) then
            if reset = '1' then 
                h_cnt <= 0;
                v_cnt <= 0;
            elsif h_cnt = 799 then
                h_cnt <= 0;
                if v_cnt = 524 then v_cnt <= 0;
                else v_cnt <= v_cnt + 1; end if;
            else
                h_cnt <= h_cnt + 1;
            end if;
        end if;
    end process;

    hsync <= '0' when (h_cnt >= 656 and h_cnt < 752) else '1';
    vsync <= '0' when (v_cnt >= 490 and v_cnt < 492) else '1';
    video_on <= '1' when (h_cnt < 640 and v_cnt < 480) else '0';
    pixel_x <= std_logic_vector(to_unsigned(h_cnt, 10)) when h_cnt < 640 
           else (others => '0');
    pixel_y <= std_logic_vector(to_unsigned(v_cnt, 10)) when v_cnt < 480 
           else (others => '0');
end Behavioral;
