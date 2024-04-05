----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:  13:09:16 12/17/2015 
-- Module Name:  COINCIDENCE_UNIT - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity COINCIDENCE_UNIT is
    generic(
        N            : integer := 4
    );
    port(        
        LOCAL_CLOCK  : IN  STD_LOGIC;
    
        PULSE_VECTOR : IN  STD_LOGIC_VECTOR(N-1 DOWNTO 0);
        
        VECTOR       : OUT STD_LOGIC_VECTOR(14 DOWNTO 0)
    );
end COINCIDENCE_UNIT;

architecture Behavioral of COINCIDENCE_UNIT is

    component PULSE_FORMATTER is
        Port (
            LOCAL_CLOCK     : IN    STD_LOGIC;    

            PULSE_IN        : IN    STD_LOGIC;

            PULSE_OUT       : OUT   STD_LOGIC
        );
    end component;
    
    signal P_VECTOR : std_logic_vector(14 downto 0) := (others => '0');

begin

    process(LOCAL_CLOCK)
    begin
        if(LOCAL_CLOCK'event and LOCAL_CLOCK = '1') then
            -- A B C D
            P_VECTOR( 0) <= PULSE_VECTOR(N-N);
            P_VECTOR( 1) <= PULSE_VECTOR(N-(N-1));
            P_VECTOR( 2) <= PULSE_VECTOR(N-(N-2));
            P_VECTOR( 3) <= PULSE_VECTOR(N-(N-3));
            -- AB AC AD BC BD CD
            P_VECTOR( 4) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-1));
            P_VECTOR( 5) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-2));
            P_VECTOR( 6) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-3));
            P_VECTOR( 7) <= PULSE_VECTOR(N-(N-1)) AND PULSE_VECTOR(N-(N-2));
            P_VECTOR( 8) <= PULSE_VECTOR(N-(N-1)) AND PULSE_VECTOR(N-(N-3));
            P_VECTOR( 9) <= PULSE_VECTOR(N-(N-2)) AND PULSE_VECTOR(N-(N-3));
            -- ABC ABD ACD BCD
            P_VECTOR(10) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-1)) AND PULSE_VECTOR(N-(N-2));
            P_VECTOR(11) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-1)) AND PULSE_VECTOR(N-(N-3));
            P_VECTOR(12) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-2)) AND PULSE_VECTOR(N-(N-3));
            P_VECTOR(13) <= PULSE_VECTOR(N-(N-1)) AND PULSE_VECTOR(N-(N-2)) AND PULSE_VECTOR(N-(N-3));
            -- ABCD
            P_VECTOR(14) <= PULSE_VECTOR(N-N) AND PULSE_VECTOR(N-(N-1)) AND PULSE_VECTOR(N-(N-2)) AND PULSE_VECTOR(N-(N-3));
        end if;
    end process;
    
    GENERATE_FORMATTED_PULSE:
    for i in 0 to 14 generate
        GENERATE_TICKS : PULSE_FORMATTER
            port map(
                LOCAL_CLOCK => LOCAL_CLOCK,    
                                
                PULSE_IN    => P_VECTOR(i),   
                                
                PULSE_OUT   => VECTOR(i)
            );
    end generate GENERATE_FORMATTED_PULSE;

end Behavioral;

