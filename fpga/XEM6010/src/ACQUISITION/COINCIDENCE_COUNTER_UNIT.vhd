----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  13:40:13 12/17/2015 
-- Module Name:  COINCIDENCE_COUNTER_UNIT - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity COINCIDENCE_COUNTER_UNIT is
    port(
        LOCAL_CLOCK  : IN  STD_LOGIC;
        RESET        : IN  STD_LOGIC;
        
        PULSE_IN     : IN  STD_LOGIC;
        
        COINCIDENCES : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
end COINCIDENCE_COUNTER_UNIT;

architecture Behavioral of COINCIDENCE_COUNTER_UNIT is

    signal MESSAGE_COUNTER : std_logic_vector(31 downto 0) := (others => '0');

begin

    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            if(RESET = '1') then
                MESSAGE_COUNTER <= (others => '0');
            elsif(PULSE_IN = '1') then
                MESSAGE_COUNTER <= std_logic_vector(unsigned(MESSAGE_COUNTER) + 1);
            end if;
        end if;
    end process;
    
    COINCIDENCES <= MESSAGE_COUNTER;

end Behavioral;

