----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  11:40:22 10/22/2015 
-- Module Name:  PULSE_FORMATTER - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity PULSE_FORMATTER is
   Port (
      LOCAL_CLOCK     : IN    STD_LOGIC;    

      PULSE_IN        : IN    STD_LOGIC;

      PULSE_OUT       : OUT   STD_LOGIC
   );
end PULSE_FORMATTER;

architecture Behavioral of PULSE_FORMATTER is

    signal PULSE_IN_R2 : STD_LOGIC := '0';

begin

   process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            PULSE_IN_R2 <= PULSE_IN;
        end if;
    end process;
    
    PULSE_OUT <= PULSE_IN AND NOT(PULSE_IN_R2);
	 
	 -- PULSE_IN     _____----___________
	 -- PULSE_IN_R2  ______----__________
	 -- PULSE_OUT    _____-______________

end Behavioral;

