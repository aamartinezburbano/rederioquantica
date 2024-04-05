----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  15:12:30 12/16/2015 
-- Module Name:  Tau_Counter - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity TAU_COUNTER is
    Port(
            LOCAL_CLOCK  : in  STD_LOGIC;
            PULSE_IN     : in  STD_LOGIC;
            TAU          : in  STD_LOGIC_VECTOR(15 downto 0);
            PULSE_OUT    : out STD_LOGIC
    );
end TAU_COUNTER;

architecture Behavioral of TAU_COUNTER is
    
    signal HOLD_TAU            : STD_LOGIC := '0';
    signal COUNTING_TAU        : STD_LOGIC := '0';
    signal TAU_FLAG            : STD_LOGIC := '0';
    signal TAU_COUNTER         : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    
    signal s1, s2, s3, s4      : std_logic := '0';
    signal s5                  : std_logic_vector(3 downto 0) := (others => '0');
    
    signal r1, r2, r3, r4      : std_logic := '0';
    signal r5                  : std_logic_vector(3 downto 0) := (others => '0');
    
begin

    -- TRANSMITTING
    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if(COUNTING_TAU = '1') then
                if(TAU_FLAG = '1') then -- TAU_FLAG <-> TAU_FINISHED
                    HOLD_TAU <= '0';
                else
                    HOLD_TAU <= '1';
                end if;
            end if;
        end if;
    end process;
    COUNTING_TAU <= PULSE_IN OR HOLD_TAU;
    --=============

    -- BAUD COUNTER
    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if(COUNTING_TAU = '1') then
                if(TAU_FLAG = '1') then
                    TAU_COUNTER <= (others => '0');
                else
                    TAU_COUNTER <= TAU_COUNTER + "1";
                end if;
            end if;
        end if;
    end process;
    r1 <= '1' when TAU_COUNTER(3  downto  0) = TAU(3  downto  0) else '0';
    r2 <= '1' when TAU_COUNTER(7  downto  4) = TAU(7  downto  4) else '0';
    r3 <= '1' when TAU_COUNTER(11 downto  8) = TAU(11 downto  8) else '0';
    r4 <= '1' when TAU_COUNTER(15 downto 12) = TAU(15 downto 12) else '0';

    r5 <= r1 & r2 & r3 & r4;
    TAU_FLAG <= '1' when r5 = x"F" else '0';
    --=============
    
    s1 <= '1' when TAU(3  downto  0) = x"0" else '0';
    s2 <= '1' when TAU(7  downto  4) = x"0" else '0';
    s3 <= '1' when TAU(11 downto  8) = x"0" else '0';
    s4 <= '1' when TAU(15 downto 12) = x"0" else '0';
    
    s5 <= s1 & s2 & s3 & s4;

    PULSE_OUT <= PULSE_IN when s5 = x"F" else TAU_FLAG;

end Behavioral;

