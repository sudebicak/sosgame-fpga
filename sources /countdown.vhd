----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;
entity countdown_timer is
    Port (
        clk           : in  STD_LOGIC;
        reset_btn     : in  STD_LOGIC; 
        timer_reset   : in  STD_LOGIC;  
        timer_expired : out STD_LOGIC;
        time_left     : out STD_LOGIC_VECTOR(3 downto 0)  -- 0-15, VGA için
    );
end countdown_timer;
 
architecture Behavioral of countdown_timer is

    constant ONE_SEC : integer := 25173010;
 
    signal sec_cnt      : integer range 0 to 25173010 := 0;
    signal time_reg     : integer range 0 to 15 := 15;
    signal expired_reg  : std_logic := '0';
 
begin
 
    time_left     <= std_logic_vector(to_unsigned(time_reg, 4));
    timer_expired <= expired_reg;
 
    process(clk)
    begin
        if rising_edge(clk) then
            expired_reg <= '0';  
 
            if reset_btn = '1' or timer_reset = '1' then
                time_reg <= 15;
                sec_cnt  <= 0;
 
            elsif time_reg = 0 then
                if expired_reg = '0' then
                    expired_reg <= '1';
                end if;
 
            else
                if sec_cnt = ONE_SEC - 1 then
                    sec_cnt  <= 0;
                    time_reg <= time_reg - 1;
                else
                    sec_cnt <= sec_cnt + 1;
                end if;
            end if;
 
        end if;
    end process;
 
end Behavioral;

