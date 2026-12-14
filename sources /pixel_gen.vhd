----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.04.2026 12:05:45
-- Design Name: 
-- Module Name: pixel_gen - Behavioral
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

entity pixel_gen is
    Port (
        video_on    : in  STD_LOGIC;
        pixel_x     : in  std_logic_vector(9 downto 0);
        pixel_y     : in  std_logic_vector(9 downto 0);
        cursor_x    : in  std_logic_vector(2 downto 0);
        cursor_y    : in  std_logic_vector(2 downto 0);
        board_in    : in  std_logic_vector(71 downto 0);
        p1_score     : in  std_logic_vector(4 downto 0);
        p2_score     : in  std_logic_vector(4 downto 0);
        who_playing  : in  std_logic;
        time_left    : in  std_logic_vector(3 downto 0);

        vga_red     : out std_logic_vector(3 downto 0);
        vga_green   : out std_logic_vector(3 downto 0);
        vga_blue    : out std_logic_vector(3 downto 0)
    );
end pixel_gen;

architecture Behavioral of pixel_gen is
    constant GRID_X_START : integer := 140;
    constant GRID_Y_START : integer := 60;
    constant CELL_SIZE    : integer := 60;
    
        constant BAR_Y_START  : integer := 5;   -- üst bar başlangıcı
    constant BAR_Y_END    : integer := 50;  -- üst bar bitişi
    constant DIGIT_W      : integer := 8;   -- digit genişliği 
    constant DIGIT_H      : integer := 12;  -- digit yüksekliği 
 
    -- P1 skor pozisyonu (sol)
    constant P1_LABEL_X   : integer := 20;
    constant P1_SCORE_X   : integer := 60;
    constant SCORE_Y      : integer := 10;
 
    -- Timer pozisyonu (orta)
    constant TIMER_LABEL_X : integer := 260;
    constant TIMER_SCORE_X : integer := 310;
 
    -- P2 skor pozisyonu (sağ)
    constant P2_LABEL_X   : integer := 490;
    constant P2_SCORE_X   : integer := 530;
    
    signal px_int, py_int : integer;
    signal cx_int, cy_int : integer;
    signal rel_x, rel_y : integer range 0 to 59; -- Hücre içindeki yerel koordinat
    signal cell_x, cell_y : integer range 0 to 5;
    signal draw_s, draw_o : boolean;
    
    
    signal p1_int, p2_int, time_int : integer range 0 to 31;
    signal p1_tens, p1_ones : integer range 0 to 9;
    signal p2_tens, p2_ones : integer range 0 to 9;
    signal tm_tens, tm_ones : integer range 0 to 9;
    
    -- 5x7 piksel font (0-9 rakamları, 5 sütun x 7 satır)
    -- Her rakam 7 satır, her satır 5 bit (MSB solda)
    
    type digit_row_t is array (0 to 6) of std_logic_vector(4 downto 0);
    type font_t is array (0 to 9) of digit_row_t;
 
    constant FONT : font_t := (
        -- 0
        (  "01110", "10001", "10011", "10101", "11001", "10001", "01110" ),
        -- 1
        (  "00100", "01100", "00100", "00100", "00100", "00100", "01110" ),
        -- 2
        (  "01110", "10001", "00001", "00010", "00100", "01000", "11111" ),
        -- 3
        (  "01110", "10001", "00001", "00110", "00001", "10001", "01110" ),
        -- 4
        (  "00010", "00110", "01010", "10010", "11111", "00010", "00010" ),
        -- 5
        (  "11111", "10000", "11110", "00001", "00001", "10001", "01110" ),
        -- 6
        (  "01110", "10000", "10000", "11110", "10001", "10001", "01110" ),
        -- 7
        (  "11111", "00001", "00010", "00100", "01000", "01000", "01000" ),
        -- 8
        (  "01110", "10001", "10001", "01110", "10001", "10001", "01110" ),
        -- 9
        (  "01110", "10001", "10001", "01111", "00001", "00001", "01110" )
    );
 
    -- --------------------------------------------------------
    -- Fonksiyon: belirli bir koordinatta rakam pikseli var mı?
    -- base_x, base_y: rakamın sol-üst köşesi
    -- digit: 0-9
    -- scale: 1=8x12, 2=16x14 vb. (biz scale=1 kullanacağız 5x7)
    -- --------------------------------------------------------
    function digit_pixel(
        px     : integer;
        py     : integer;
        base_x : integer;
        base_y : integer;
        digit  : integer
    ) return boolean is
        variable lx, ly   : integer;
        variable col, row : integer;
        variable d        : integer;
    begin
        lx := px - base_x;
        ly := py - base_y;
        if lx < 0 or lx >= 5 or ly < 0 or ly >= 7 then
            return false;
        end if;
        col := 4 - lx;  -- MSB solda
        row := ly;
        d := digit;
        if d < 0 or d > 9 then d := 0; end if;
        return FONT(d)(row)(col) = '1';
    end function;
 
begin
    -- Bölme işlemlerini statik hale getiriyoruz, Pikseller çizilirken hesaplanmayacak
    p1_tens <= to_integer(unsigned(p1_score)) / 10;
    p1_ones <= to_integer(unsigned(p1_score)) mod 10;
    p2_tens <= to_integer(unsigned(p2_score)) / 10;
    p2_ones <= to_integer(unsigned(p2_score)) mod 10;
    tm_tens <= to_integer(unsigned(time_left)) / 10;
    tm_ones <= to_integer(unsigned(time_left)) mod 10;
    
    -- Integer dönüşümleri
    
    px_int   <= to_integer(unsigned(pixel_x));
    py_int   <= to_integer(unsigned(pixel_y));
    cx_int   <= to_integer(unsigned(cursor_x));
    cy_int   <= to_integer(unsigned(cursor_y));
    p1_int   <= to_integer(unsigned(p1_score));
    p2_int   <= to_integer(unsigned(p2_score));
    time_int <= to_integer(unsigned(time_left));
 
    ----------------------------------------------------------
    -- Grid hücre koordinatları
    cell_x <= (px_int - GRID_X_START) / CELL_SIZE when (px_int >= GRID_X_START) else 0;
    cell_y <= (py_int - GRID_Y_START) / CELL_SIZE when (py_int >= GRID_Y_START) else 0;
    rel_x  <= (px_int - GRID_X_START) rem CELL_SIZE when (px_int >= GRID_X_START) else 0;
    rel_y  <= (py_int - GRID_Y_START) rem CELL_SIZE when (py_int >= GRID_Y_START) else 0;
 
    ----------------------------------------------------------
    -- S harfi çizimi
    draw_s <= (rel_y = 15 and rel_x >= 15 and rel_x <= 45) or
              (rel_y = 30 and rel_x >= 15 and rel_x <= 45) or
              (rel_y = 45 and rel_x >= 15 and rel_x <= 45) or
              (rel_x = 15 and rel_y >= 15 and rel_y <= 30) or
              (rel_x = 45 and rel_y >= 30 and rel_y <= 45);
 
    ----------------------------------------------------------
    -- O harfi çizimi
    draw_o <= (rel_x >= 15 and rel_x <= 45 and (rel_y = 15 or rel_y = 45)) or
              (rel_y >= 15 and rel_y <= 45 and (rel_x = 15 or rel_x = 45));
 
    ----------------------------------------------------------
    process(video_on, px_int, py_int, cx_int, cy_int,
            cell_x, cell_y, rel_x, rel_y, board_in,
            draw_s, draw_o, p1_int, p2_int, time_int, who_playing, p1_tens, p1_ones, p2_tens, p2_ones, tm_tens, tm_ones)
        variable bit_idx  : integer;
        variable val      : std_logic_vector(1 downto 0);
        
    begin
        vga_red   <= "0000";
        vga_green <= "0000";
        vga_blue  <= "0000";
 
        if video_on = '1' then
 
            -- ÜST BAR
            if py_int >= BAR_Y_START and py_int < BAR_Y_START + 40 then
 
                -- P1 etiketi "P1:" (3 harf, basit çizgi font)
                -- P
                if px_int >= P1_LABEL_X and px_int < P1_LABEL_X + 30 then
                    -- "P1" yazısı için basit dikdörtgen bloklar
                    -- P harfi
                    if px_int >= P1_LABEL_X and px_int < P1_LABEL_X + 5 and
                       py_int >= SCORE_Y and py_int < SCORE_Y + 7 then
                        if (px_int - P1_LABEL_X = 0) or
                           (py_int = SCORE_Y and px_int - P1_LABEL_X < 4) or
                           (py_int = SCORE_Y + 3 and px_int - P1_LABEL_X < 4) or
                           (px_int - P1_LABEL_X = 3 and py_int < SCORE_Y + 4) then
                            -- P1 rengi: who_playing=0 - yeşil (aktif), gri (pasif)
                            if who_playing = '0' then
                                vga_red <= "0000"; vga_green <= "1111"; vga_blue <= "0000";
                            else
                                vga_red <= "0110"; vga_green <= "0110"; vga_blue <= "0110";
                            end if;
                        end if;
                    end if;
                end if;
 
                -- P1 skoru (tens)
                if digit_pixel(px_int, py_int, P1_SCORE_X, SCORE_Y, p1_tens) then
                    if who_playing = '0' then
                        vga_red <= "0000"; vga_green <= "1111"; vga_blue <= "0000";
                    else
                        vga_red <= "0110"; vga_green <= "0110"; vga_blue <= "0110";
                    end if;
                end if;
                -- P1 skoru (ones)
                if digit_pixel(px_int, py_int, P1_SCORE_X + 6, SCORE_Y, p1_ones) then
                    if who_playing = '0' then
                        vga_red <= "0000"; vga_green <= "1111"; vga_blue <= "0000";
                    else
                        vga_red <= "0110"; vga_green <= "0110"; vga_blue <= "0110";
                    end if;
                end if;
 
                -- Timer (ortada) - sarı renk
                if digit_pixel(px_int, py_int, TIMER_SCORE_X, SCORE_Y, tm_tens) then
                    vga_red <= "1111"; vga_green <= "1111"; vga_blue <= "0000";
                end if;
                if digit_pixel(px_int, py_int, TIMER_SCORE_X + 6, SCORE_Y, tm_ones) then
                    vga_red <= "1111"; vga_green <= "1111"; vga_blue <= "0000";
                end if;
 
                -- P2 skoru (tens)
                if digit_pixel(px_int, py_int, P2_SCORE_X, SCORE_Y, p2_tens) then
                    if who_playing = '1' then
                        vga_red <= "1111"; vga_green <= "0100"; vga_blue <= "0000";
                    else
                        vga_red <= "0110"; vga_green <= "0110"; vga_blue <= "0110";
                    end if;
                end if;
                -- P2 skoru (ones)
                if digit_pixel(px_int, py_int, P2_SCORE_X + 6, SCORE_Y, p2_ones) then
                    if who_playing = '1' then
                        vga_red <= "1111"; vga_green <= "0100"; vga_blue <= "0000";
                    else
                        vga_red <= "0110"; vga_green <= "0110"; vga_blue <= "0110";
                    end if;
                end if;
 
                -- Üst bar alt çizgisi (beyaz ayırıcı)
                if py_int = BAR_Y_START + 39 then
                    vga_red <= "1111"; vga_green <= "1111"; vga_blue <= "1111";
                end if;
 
            end if;
 
            -----------------------------
            -- OYUN ALANI (6x6 Grid)
            if (px_int >= GRID_X_START and px_int < GRID_X_START + 360 and
                py_int >= GRID_Y_START and py_int < GRID_Y_START + 360) then
 
                -- Izgara çizgileri (beyaz)
                if ((px_int - GRID_X_START) rem 60 = 0 or
                    (py_int - GRID_Y_START) rem 60 = 0) then
                    vga_red <= "1111"; vga_green <= "1111"; vga_blue <= "1111";
 
                -- İmleç (sarı kenarlık)
                elsif (cell_x = cx_int and cell_y = cy_int and
                       (rel_x < 3 or rel_x > 56 or rel_y < 3 or rel_y > 56)) then
                    vga_red <= "1111"; vga_green <= "1111"; vga_blue <= "0000";
 
                -- Harfler
                else
                    bit_idx := (cell_y * 6 + cell_x) * 2;
                    val := board_in(bit_idx + 1 downto bit_idx);
 
                    if val = "01" and draw_s then      -- S: mavi
                        vga_blue <= "1111";
                    elsif val = "10" and draw_o then   -- O: kırmızı
                        vga_red <= "1111";
                    end if;
                end if;
 
            end if;
 
        end if;
    end process;
 
end Behavioral;

    
