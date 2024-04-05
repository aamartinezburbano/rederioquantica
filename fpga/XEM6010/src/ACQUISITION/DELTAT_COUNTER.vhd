----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  15:57:40 12/16/2015 
-- Module Name:  DeltaT_Counter - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity DELTAT_COUNTER is
    Port(
            LOCAL_CLOCK : in  STD_LOGIC;
            PULSE_IN    : in  STD_LOGIC;
            DELTA_T     : in  STD_LOGIC_VECTOR(15 downto 0);
            PULSE_OUT   : out STD_LOGIC
    );
end DELTAT_COUNTER;

architecture Behavioral of DELTAT_COUNTER is
    
    signal HOLD_DELTA_T        : STD_LOGIC := '0';
    signal COUNTING_DELTA_T    : STD_LOGIC := '0';
    signal DELTA_T_FLAG        : STD_LOGIC := '0';
    signal DELTA_T_COUNTER     : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    
    signal s1, s2, s3, s4      : std_logic := '0';
    signal s5                  : std_logic_vector(3 downto 0) := (others => '0');
    
    signal r1, r2, r3, r4      : std_logic := '0';
    signal r5                  : std_logic_vector(3 downto 0) := (others => '0');
    
begin

    -- TRANSMITTING
    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if(COUNTING_DELTA_T = '1') then
                if(DELTA_T_FLAG = '1') then
                    HOLD_DELTA_T <= '0';
                else
                    HOLD_DELTA_T <= '1';
                end if;
            end if;
        end if;
    end process;
    COUNTING_DELTA_T <= PULSE_IN OR HOLD_DELTA_T;
    --=============

    -- BAUD COUNTER
    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if(COUNTING_DELTA_T = '1') then
                if(DELTA_T_FLAG = '1') then
                    DELTA_T_COUNTER <= (others => '0');
                else
                    DELTA_T_COUNTER <= DELTA_T_COUNTER + "1";
                end if;
            end if;
        end if;
    end process;
    r1 <= '1' when DELTA_T_COUNTER(3  downto  0) = DELTA_T(3  downto  0) else '0';
    r2 <= '1' when DELTA_T_COUNTER(7  downto  4) = DELTA_T(7  downto  4) else '0';
    r3 <= '1' when DELTA_T_COUNTER(11 downto  8) = DELTA_T(11 downto  8) else '0';
    r4 <= '1' when DELTA_T_COUNTER(15 downto 12) = DELTA_T(15 downto 12) else '0';

    r5 <= r1 & r2 & r3 & r4;
    DELTA_T_FLAG <= '1' when r5 = x"F" else '0';
    --=============

    s1 <= '1' when DELTA_T(3  downto  0) = x"0" else '0';
    s2 <= '1' when DELTA_T(7  downto  4) = x"0" else '0';
    s3 <= '1' when DELTA_T(11 downto  8) = x"0" else '0';
    s4 <= '1' when DELTA_T(15 downto 12) = x"0" else '0';
    
    s5 <= s1 & s2 & s3 & s4;

    PULSE_OUT <= PULSE_IN when s5 = x"F" else (COUNTING_DELTA_T AND NOT(DELTA_T_FLAG));

end Behavioral;

