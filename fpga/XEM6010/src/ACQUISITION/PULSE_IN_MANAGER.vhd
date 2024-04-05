----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  12:59:55 12/17/2015 
-- Module Name:  PULSE_IN_MANAGER - Behavioral
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity PULSE_IN_MANAGER is
    port(
        LOCAL_CLOCK : IN  STD_LOGIC;    

        PULSE_IN    : IN  STD_LOGIC;
        
        TAU         : IN  STD_LOGIC_VECTOR(15 downto 0);
        DELTA_T     : IN  STD_LOGIC_VECTOR(15 downto 0);

        PULSE_OUT   : OUT STD_LOGIC
    );
end PULSE_IN_MANAGER;

architecture Behavioral of PULSE_IN_MANAGER is

    component PULSE_FORMATTER is
        Port (
            LOCAL_CLOCK : IN  STD_LOGIC;    
            PULSE_IN    : IN  STD_LOGIC;
            PULSE_OUT   : OUT STD_LOGIC
        );
    end component;
    
    component TAU_AND_DELTAT_COUNTER is
        Port(
                LOCAL_CLOCK : in  STD_LOGIC;
                PULSE_IN    : in  STD_LOGIC;
                TAU         : in  STD_LOGIC_VECTOR(15 downto 0);
                DELTA_T     : in  STD_LOGIC_VECTOR(15 downto 0);
                PULSE_OUT   : out STD_LOGIC
        );
    end component;
    
    signal FORMATTED_PULSE : std_logic := '0';

begin

    P_IN : PULSE_FORMATTER
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,    
                     
            PULSE_IN    => PULSE_IN,   
                     
            PULSE_OUT   => FORMATTED_PULSE  
        );
        
    TAU_DELTAT : TAU_AND_DELTAT_COUNTER
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            
            PULSE_IN    => FORMATTED_PULSE,        
            
            TAU         => TAU,            
            DELTA_T     => DELTA_T,        
            
            PULSE_OUT   => PULSE_OUT    
        );

end Behavioral;

