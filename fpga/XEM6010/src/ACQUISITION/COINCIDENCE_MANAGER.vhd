----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:    15:18:43 12/17/2015
-- Module Name:    COINCIDENCE_MANAGER - Behavioral
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity COINCIDENCE_MANAGER is
    generic(
        N              : integer := 4
    );
    port(
        LOCAL_CLOCK  : IN  STD_LOGIC;
        RESET        : IN  STD_LOGIC;
    
        PULSE_VECTOR : IN  STD_LOGIC_VECTOR(N-1 DOWNTO 0);
        
        COUNTS_A     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_B     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_C     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_D     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_AB    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_AC    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_AD    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_BC    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_BD    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_CD    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ABC   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ABD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ACD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_BCD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
        COUNTS_ABCD  : OUT STD_LOGIC_VECTOR(31  DOWNTO 0)
    );
end COINCIDENCE_MANAGER;

architecture Behavioral of COINCIDENCE_MANAGER is

    component COINCIDENCE_UNIT is
        generic(
            N              : integer := 4
        );
        port(        
            LOCAL_CLOCK  : IN  STD_LOGIC;
        
            PULSE_VECTOR : IN  STD_LOGIC_VECTOR(N-1 DOWNTO 0);
            
            VECTOR       : OUT STD_LOGIC_VECTOR(14 DOWNTO 0)
        );
    end component;
    
    component COINCIDENCE_COUNTER is
        port(
            LOCAL_CLOCK : IN  STD_LOGIC;
            RESET       : IN  STD_LOGIC;
            
            VECTOR      : IN  STD_LOGIC_VECTOR(14  DOWNTO 0);
            
            COUNTS_A     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_B     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_C     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_D     : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_AB    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_AC    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_AD    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_BC    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_BD    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_CD    : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_ABC   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_ABD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_ACD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_BCD   : OUT STD_LOGIC_VECTOR(31  DOWNTO 0);
            COUNTS_ABCD  : OUT STD_LOGIC_VECTOR(31  DOWNTO 0)
        );
    end component;
    
    signal VECTOR : std_logic_vector(14 downto 0) := (others => '0');

begin

    C_UNIT : COINCIDENCE_UNIT
        generic map(
            N => N
        )
        port map(        
            LOCAL_CLOCK  => LOCAL_CLOCK,
                       
            PULSE_VECTOR => PULSE_VECTOR,
                        
            VECTOR       => VECTOR     
        );
    
    C_COUNTER : COINCIDENCE_COUNTER
        port map(
            LOCAL_CLOCK => LOCAL_CLOCK,
            RESET       => RESET,      
                        
            VECTOR      => VECTOR,     
                        
            COUNTS_A    => COUNTS_A,   
            COUNTS_B    => COUNTS_B,   
            COUNTS_C    => COUNTS_C,   
            COUNTS_D    => COUNTS_D,   
            COUNTS_AB   => COUNTS_AB,  
            COUNTS_AC   => COUNTS_AC,  
            COUNTS_AD   => COUNTS_AD,  
            COUNTS_BC   => COUNTS_BC,  
            COUNTS_BD   => COUNTS_BD,  
            COUNTS_CD   => COUNTS_CD,  
            COUNTS_ABC  => COUNTS_ABC, 
            COUNTS_ABD  => COUNTS_ABD, 
            COUNTS_ACD  => COUNTS_ACD, 
            COUNTS_BCD  => COUNTS_BCD, 
            COUNTS_ABCD => COUNTS_ABCD
        );

end Behavioral;

