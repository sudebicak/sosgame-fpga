
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity gamelogic is
    Port (
        clk               : in  STD_LOGIC;
        reset_btn         : in  STD_LOGIC;
        btn_u, btn_d, btn_l, btn_r : in STD_LOGIC; -- Navigation
        btn_center        : in  STD_LOGIC; -- placing
        sw_s_or_o         : in  STD_LOGIC; -- '0' for S, '1' for O
        
        current_p1_score  : out std_logic_vector(4 downto 0); -- 0-18 ,5 bit
        current_p2_score  : out std_logic_vector(4 downto 0);
        who_is_playing    : out std_logic;
        cursor_x_out      : out std_logic_vector(2 downto 0); -- 0-5 ,3 bit
        cursor_y_out      : out std_logic_vector(2 downto 0);
        buzzer            : out std_logic;
        board_out         : out std_logic_vector(71 downto 0);
        led_output        : out std_logic_vector(3 downto 0);
        
        timer_expired     : in  STD_LOGIC;  
        timer_reset       : out STD_LOGIC  
    );
end gamelogic;

architecture Behavioral of gamelogic is

    type game_state is (ST_RESET, ST_P1_WAIT, ST_P1_PLACE, ST_P1_CHECK, 
                         ST_P2_WAIT, ST_P2_PLACE, ST_P2_CHECK, ST_GAMEOVER);
    signal current_state, next_state : game_state := ST_RESET;
--board
    type board_type is array (0 to 5, 0 to 5) of std_logic_vector(1 downto 0);
    signal board : board_type := (others => (others => "00"));

    signal p1_score_reg, p2_score_reg : integer range 0 to 18 := 0;
    signal cur_x, cur_y : integer range 0 to 5 := 0;
    signal sos_found : std_logic := '0';
    signal board_full_signal : std_logic := '0';
    
    signal buzzer_timer : integer range 0 to 25000000 := 0; -- beep for 1 seconds
    
    constant DB_MAX : integer := 500_000; --20 ms
 
    signal db_cnt_u, db_cnt_d, db_cnt_l, db_cnt_r, db_cnt_c : integer range 0 to DB_MAX := 0;
    signal db_reg_u, db_reg_d, db_reg_l, db_reg_r, db_reg_c : std_logic := '1';
    signal clean_u, clean_d, clean_l, clean_r, clean_c       : std_logic := '1';

    signal moved_u, moved_d, moved_l, moved_r, moved_c : std_logic := '0';
 
    
    -- Buzzer / Tone generator
    type tone_t is (TONE_OFF, TONE_A4, TONE_C5, TONE_E5, TONE_G5,
                    TONE_G4, TONE_E4, TONE_C4);
    signal current_tone : tone_t := TONE_OFF;
 
    signal tone_half_period : integer range 0 to 200_000 := 0;
    signal tone_cnt         : integer range 0 to 200_000 := 0;
    signal tone_bit         : std_logic := '0';
 
    -- Melody sequencer
    -- IDLE, MOVE_BEEP, SOS_MELODY, GAMEOVER_MELODY
    type sound_state_t is (SND_IDLE, SND_MOVE, SND_SOS_1, SND_SOS_2, SND_SOS_3,
                           SND_GO_1, SND_GO_2, SND_GO_3);
    signal snd_state : sound_state_t := SND_IDLE;

    signal snd_dur_cnt : integer range 0 to 20_000_000 := 0;
 
    signal trig_move     : std_logic := '0';
    signal trig_sos      : std_logic := '0';
    signal trig_gameover : std_logic := '0';
    
    signal who_is_playing_reg : std_logic := '0';


begin
-- out
    who_is_playing <= who_is_playing_reg;
    led_output(0) <= who_is_playing_reg;
    led_output(1) <= sos_found;
    led_output(2) <= '1' when p1_score_reg > 0 else '0';
    led_output(3) <= '1' when p2_score_reg > 0 else '0';
    -- converting integers to vectors
    cursor_x_out <= std_logic_vector(to_unsigned(cur_x, 3));
    cursor_y_out <= std_logic_vector(to_unsigned(cur_y, 3));
    current_p1_score <= std_logic_vector(to_unsigned(p1_score_reg, 5));
    current_p2_score <= std_logic_vector(to_unsigned(p2_score_reg, 5));
    -- converting board to vectors for vga
    process(board)
    begin
        for i in 0 to 5 loop
            for j in 0 to 5 loop
                board_out((i*6+j)*2 + 1 downto (i*6+j)*2) <= board(i,j);
            end loop;
        end loop;
    end process;

   -- Debounce process
    process(clk)
    begin
        if rising_edge(clk) then
 
            if btn_u /= db_reg_u then
                db_reg_u <= btn_u;
                db_cnt_u <= 0;
            elsif db_cnt_u < DB_MAX then
                db_cnt_u <= db_cnt_u + 1;
            else
                clean_u <= db_reg_u;
            end if;

            if btn_d /= db_reg_d then
                db_reg_d <= btn_d;
                db_cnt_d <= 0;
            elsif db_cnt_d < DB_MAX then
                db_cnt_d <= db_cnt_d + 1;
            else
                clean_d <= db_reg_d;
            end if;

            if btn_l /= db_reg_l then
                db_reg_l <= btn_l;
                db_cnt_l <= 0;
            elsif db_cnt_l < DB_MAX then
                db_cnt_l <= db_cnt_l + 1;
            else
                clean_l <= db_reg_l;
            end if;

            if btn_r /= db_reg_r then
                db_reg_r <= btn_r;
                db_cnt_r <= 0;
            elsif db_cnt_r < DB_MAX then
                db_cnt_r <= db_cnt_r + 1;
            else
                clean_r <= db_reg_r;
            end if;

            if btn_center /= db_reg_c then
                db_reg_c <= btn_center;
                db_cnt_c <= 0;
            elsif db_cnt_c < DB_MAX then
                db_cnt_c <= db_cnt_c + 1;
            else
                clean_c <= db_reg_c;
            end if;
 
        end if;
    end process;
 

    -- state transition
    process(clk, reset_btn)
    begin
        if reset_btn = '1' then
            current_state <= ST_RESET;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    -- fsm
    process(current_state, clean_c, moved_c, sos_found, board_full_signal, board, cur_x, cur_y, timer_expired)
    begin
        timer_reset <= '0';
        next_state <= current_state;
        who_is_playing_reg <= '0';

        case current_state is
            when ST_RESET => next_state <= ST_P1_WAIT;

            when ST_P1_WAIT =>
                who_is_playing_reg <= '0';
                if clean_c = '0' and moved_c = '0' and board(cur_y, cur_x) = "00" then
                    next_state <= ST_P1_PLACE;
                    timer_reset <= '1'; 
                elsif timer_expired = '1' then
                    next_state <= ST_P2_WAIT;  
                    timer_reset <= '1';
                end if;

            when ST_P1_PLACE => next_state <= ST_P1_CHECK;

            when ST_P1_CHECK =>
                if board_full_signal = '1' then
                    next_state <= ST_GAMEOVER;
                elsif sos_found = '1' then
                    next_state <= ST_P1_WAIT;  
                else
                    next_state <= ST_P2_WAIT;
                end if;


            when ST_P2_WAIT =>
                who_is_playing_reg <= '1';
                if clean_c = '0' and moved_c = '0' and board(cur_y, cur_x) = "00" then
                    next_state <= ST_P2_PLACE;
                    timer_reset <= '1';
                elsif timer_expired = '1' then
                    next_state <= ST_P1_WAIT;  
                    timer_reset <= '1';
                end if;

            when ST_P2_PLACE => next_state <= ST_P2_CHECK;

            when ST_P2_CHECK =>
                if board_full_signal = '1' then
                    next_state <= ST_GAMEOVER;
                elsif sos_found = '1' then
                    next_state <= ST_P2_WAIT;
                else
                    next_state <= ST_P1_WAIT;
                end if;


            when ST_GAMEOVER => next_state <= ST_GAMEOVER;
                timer_reset <= '0';
            when others => next_state <= ST_RESET;
        end case;
    end process;

    
    -- Board, Cursor, Score, Sound triggers
    process(clk)
    begin
        if rising_edge(clk) then
            -- 
            trig_move     <= '0';
            trig_sos      <= '0';
            trig_gameover <= '0';
 
            if current_state = ST_RESET then
                board         <= (others => (others => "00"));
                p1_score_reg  <= 0;
                p2_score_reg  <= 0;
                cur_x         <= 0;
                cur_y         <= 0;
                moved_u <= '0'; moved_d <= '0'; 
                moved_l <= '0'; moved_r <= '0'; moved_c <= '0';
 
 
            else
                -- Cursor navigasyonu
                if clean_u = '0' and moved_u = '0' then
                    if cur_y > 0 then cur_y <= cur_y - 1; end if;
                    moved_u <= '1';
                elsif clean_u = '1' then moved_u <= '0'; end if;

                if clean_d = '0' and moved_d = '0' then
                    if cur_y < 5 then cur_y <= cur_y + 1; end if;
                    moved_d <= '1';
                elsif clean_d = '1' then moved_d <= '0'; end if;

                if clean_l = '0' and moved_l = '0' then
                    if cur_x > 0 then cur_x <= cur_x - 1; end if;
                    moved_l <= '1';
                elsif clean_l = '1' then moved_l <= '0'; end if;

                if clean_r = '0' and moved_r = '0' then
                    if cur_x < 5 then cur_x <= cur_x + 1; end if;
                    moved_r <= '1';
                elsif clean_r = '1' then moved_r <= '0'; end if;
                
                if clean_c = '0' and moved_c = '0' then
                    moved_c <= '1';
                elsif clean_c = '1' then 
                    moved_c <= '0'; 
                end if;
 
                --
                if current_state = ST_P1_PLACE or current_state = ST_P2_PLACE then
                    if sw_s_or_o = '0' then
                        board(cur_y, cur_x) <= "01";  -- S
                    else
                        board(cur_y, cur_x) <= "10";  -- O
                    end if;
                    trig_move <= '1'; 
                end if;
 
                -- Skor
                if current_state = ST_P1_CHECK and sos_found = '1' then
                    p1_score_reg <= p1_score_reg + 1;
                    trig_sos     <= '1';
                elsif current_state = ST_P2_CHECK and sos_found = '1' then
                    p2_score_reg <= p2_score_reg + 1;
                    trig_sos     <= '1';
                end if;
 
                -- Game over sesi
                if (current_state = ST_P1_CHECK or current_state = ST_P2_CHECK) 
                   and board_full_signal = '1' then
                    trig_gameover <= '1';
                end if;
 
            end if;
        end if;
    end process;
 
    --------------
    -- SOS + BOARD 
    process(board, cur_x, cur_y)
        variable s_found   : std_logic := '0';
        variable full_chk  : std_logic := '1';
    begin
        s_found := '0';
 
        -- For O-----
        if board(cur_y, cur_x) = "10" then
            if cur_x > 0 and cur_x < 5 then
                if board(cur_y, cur_x-1) = "01" and board(cur_y, cur_x+1) = "01" then s_found := '1'; end if;
            end if;
            if cur_y > 0 and cur_y < 5 then
                if board(cur_y-1, cur_x) = "01" and board(cur_y+1, cur_x) = "01" then s_found := '1'; end if;
            end if;
            if cur_x > 0 and cur_x < 5 and cur_y > 0 and cur_y < 5 then
                if board(cur_y-1, cur_x-1) = "01" and board(cur_y+1, cur_x+1) = "01" then s_found := '1'; end if;
                if board(cur_y+1, cur_x-1) = "01" and board(cur_y-1, cur_x+1) = "01" then s_found := '1'; end if;
            end if;
        end if;
 
        -- for S----
        if board(cur_y, cur_x) = "01" then
            -- Yatay
            if cur_x < 4 then
                if board(cur_y, cur_x+1) = "10" and board(cur_y, cur_x+2) = "01" then s_found := '1'; end if;
            end if;
            if cur_x > 1 then
                if board(cur_y, cur_x-1) = "10" and board(cur_y, cur_x-2) = "01" then s_found := '1'; end if;
            end if;
            -- Dikey
            if cur_y < 4 then
                if board(cur_y+1, cur_x) = "10" and board(cur_y+2, cur_x) = "01" then s_found := '1'; end if;
            end if;
            if cur_y > 1 then
                if board(cur_y-1, cur_x) = "10" and board(cur_y-2, cur_x) = "01" then s_found := '1'; end if;
            end if;
            -- sağ alt çapraz
            if cur_x < 4 and cur_y < 4 then
                if board(cur_y+1, cur_x+1) = "10" and board(cur_y+2, cur_x+2) = "01" then s_found := '1'; end if;
            end if;
            -- sol üst
            if cur_x > 1 and cur_y > 1 then
                if board(cur_y-1, cur_x-1) = "10" and board(cur_y-2, cur_x-2) = "01" then s_found := '1'; end if;
            end if;
            -- sağ üst
            if cur_x < 4 and cur_y > 1 then
                if board(cur_y-1, cur_x+1) = "10" and board(cur_y-2, cur_x+2) = "01" then s_found := '1'; end if;
            end if;
            -- sol alt
            if cur_x > 1 and cur_y < 4 then
                if board(cur_y+1, cur_x-1) = "10" and board(cur_y+2, cur_x-2) = "01" then s_found := '1'; end if;
            end if;
        end if;
 
        sos_found <= s_found;
 
        -- Board is full?
        full_chk := '1';
        for i in 0 to 5 loop
            for j in 0 to 5 loop
                if board(i,j) = "00" then full_chk := '0'; end if;
            end loop;
        end loop;
        board_full_signal <= full_chk;
    end process;
 
    --------------------------
    -- SOUND STATE MACHINE

    process(clk)
    begin
        if rising_edge(clk) then
            if reset_btn = '1' then
                snd_state    <= SND_IDLE;
                snd_dur_cnt  <= 0;
                tone_half_period <= 0;
                current_tone <= TONE_OFF;
 
            else
                case snd_state is
                    ----
                    when SND_IDLE =>
                        current_tone <= TONE_OFF;
                        if trig_gameover = '1' then
                            snd_state        <= SND_GO_1;
                            current_tone     <= TONE_G4;
                            tone_half_period <= 127551;
                            snd_dur_cnt      <= 20_000_000;   -- 200ms
                        elsif trig_sos = '1' and trig_gameover= '0' then
                            snd_state        <= SND_SOS_1;
                            current_tone     <= TONE_C5;
                            tone_half_period <= 95602;
                            snd_dur_cnt      <= 15_000_000;   -- 150ms
                        elsif trig_move = '1' and trig_sos = '0' and trig_gameover ='0' then
                            snd_state        <= SND_MOVE;
                            current_tone     <= TONE_A4;
                            tone_half_period <= 113636;
                            snd_dur_cnt      <= 8_000_000;    -- 80ms
                        end if;
 
                    -- ---- Move kısa bip ----
                    when SND_MOVE =>
                        if trig_gameover = '1' then
                            snd_state <= SND_GO_1; current_tone <= TONE_G4;
                            tone_half_period <= 127551; snd_dur_cnt <= 20_000_000;
                        elsif trig_sos = '1' then      
                            snd_state        <= SND_SOS_1;
                            current_tone     <= TONE_C5;
                            tone_half_period <= 95602;
                            snd_dur_cnt      <= 15_000_000;
                        elsif snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state    <= SND_IDLE;
                            current_tone <= TONE_OFF;
                        end if;
                    -- ---- SOS C5 - E5 - G5 ----
                    when SND_SOS_1 =>
                        if trig_gameover = '1' then
                            snd_state <= SND_GO_1; current_tone <= TONE_G4;
                            tone_half_period <= 127551; snd_dur_cnt <= 20_000_000;
                        elsif snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state        <= SND_SOS_2;
                            current_tone     <= TONE_E5;
                            tone_half_period <= 75873;
                            snd_dur_cnt      <= 15_000_000;
                        end if;
 
                    when SND_SOS_2 =>
                        if trig_gameover = '1' then
                            snd_state <= SND_GO_1; current_tone <= TONE_G4;
                            tone_half_period <= 127551; snd_dur_cnt <= 20_000_000;
                        elsif snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state        <= SND_SOS_3;
                            current_tone     <= TONE_G5;
                            tone_half_period <= 63776;
                            snd_dur_cnt      <= 20_000_000;
                        end if;
 
                    when SND_SOS_3 =>
                        if trig_gameover = '1' then
                            snd_state <= SND_GO_1; current_tone <= TONE_G4;
                            tone_half_period <= 127551; snd_dur_cnt <= 20_000_000;
                        elsif snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state    <= SND_IDLE;
                            current_tone <= TONE_OFF;
                        end if;
 
                    -- ---- Gameover G4 - E4 - C4 ----
                    when SND_GO_1 =>
                        if snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state        <= SND_GO_2;
                            current_tone     <= TONE_E4;
                            tone_half_period <= 151515;
                            snd_dur_cnt      <= 20_000_000;
                        end if;
 
                    when SND_GO_2 =>
                        if snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state        <= SND_GO_3;
                            current_tone     <= TONE_C4;
                            tone_half_period <= 190839;
                            snd_dur_cnt      <= 20_000_000;
                        end if;
 
                    when SND_GO_3 =>
                        if snd_dur_cnt > 0 then
                            snd_dur_cnt <= snd_dur_cnt - 1;
                        else
                            snd_state    <= SND_IDLE;
                            current_tone <= TONE_OFF;
                        end if;
 
                    when others =>
                        snd_state    <= SND_IDLE;
                        current_tone <= TONE_OFF;
                end case;
            end if;
        end if;
    end process;
 
    ---------
    -- Tone oscillator
    process(clk)
    begin
        if rising_edge(clk) then
            if current_tone = TONE_OFF then
                tone_cnt <= 0;
                tone_bit <= '0';
            else
                if tone_cnt >= tone_half_period then
                    tone_cnt <= 0;
                    tone_bit <= not tone_bit;
                else
                    tone_cnt <= tone_cnt + 1;
                end if;
            end if;
        end if;
    end process;
 
    buzzer <= tone_bit;
 
end Behavioral;
