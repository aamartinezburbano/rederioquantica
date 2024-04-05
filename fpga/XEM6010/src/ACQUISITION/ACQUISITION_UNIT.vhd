----------------------------------------------------------------------------------
-- Company:      CETUC - Optoelectronics Laboratory
-- Engineer:     Felipe Calliari
-- Create Date:    15:26:46 12/17/2015 
-- Module Name:    ACQUISITION_UNIT - Behavioral 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity ACQUISITION_UNIT is
    generic(
            N        : integer := 4
        );
    port(
        LOCAL_CLOCK  : IN  STD_LOGIC; 
        RESET        : IN  STD_LOGIC;
            
        INPUT_PULSES : IN  STD_LOGIC_VECTOR(N-1 downto 0);
        
        TAU_A        : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_A    : IN  STD_LOGIC_VECTOR(15  downto 0);
        
        TAU_B        : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_B    : IN  STD_LOGIC_VECTOR(15  downto 0);
        
        TAU_C        : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_C    : IN  STD_LOGIC_VECTOR(15  downto 0);

        TAU_D        : IN  STD_LOGIC_VECTOR(15  downto 0);
        DELTA_T_D    : IN  STD_LOGIC_VECTOR(15  downto 0);
        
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
end ACQUISITION_UNIT;

architecture Behavioral of ACQUISITION_UNIT is

    component NBIT_PULSE_MANAGER is
        generic(
            N              : integer := 4
        );
        port(
            LOCAL_CLOCK    : IN  STD_LOGIC;    
            
            INPUT_PULSES   : IN  STD_LOGIC_VECTOR(N-1 downto 0);
            
            TAU_A          : IN  STD_LOGIC_VECTOR(15  downto 0);
            DELTA_T_A      : IN  STD_LOGIC_VECTOR(15  downto 0);
            
            TAU_B          : IN  STD_LOGIC_VECTOR(15  downto 0);
            DELTA_T_B      : IN  STD_LOGIC_VECTOR(15  downto 0);
            
            TAU_C          : IN  STD_LOGIC_VECTOR(15  downto 0);
            DELTA_T_C      : IN  STD_LOGIC_VECTOR(15  downto 0);
            
            TAU_D          : IN  STD_LOGIC_VECTOR(15  downto 0);
            DELTA_T_D      : IN  STD_LOGIC_VECTOR(15  downto 0);

            OUTPUT_PULSES  : OUT STD_LOGIC_VECTOR(N-1 downto 0)
        );
    end component;
    
    component COINCIDENCE_MANAGER is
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
    end component;
    
    signal PULSE_VECTOR : std_logic_vector(N-1 downto 0) := (others => '0');

begin

    PULSE : NBIT_PULSE_MANAGER
        generic map(
            N => N
        )
        port map(
            LOCAL_CLOCK   => LOCAL_CLOCK,  
                             
            INPUT_PULSES  => INPUT_PULSES, 
                             
            TAU_A         => TAU_A,        
            DELTA_T_A     => DELTA_T_A,
                          
            TAU_B         => TAU_B,        
            DELTA_T_B     => DELTA_T_B,
                          
            TAU_C         => TAU_C,        
            DELTA_T_C     => DELTA_T_C,         

            TAU_D         => TAU_D,        
            DELTA_T_D     => DELTA_T_D,         
                          
            OUTPUT_PULSES => PULSE_VECTOR
        );
    
    COINCIDENCE : COINCIDENCE_MANAGER
        generic map(
            N => N
        )
        port map(    
            LOCAL_CLOCK  => LOCAL_CLOCK, 
            RESET        => RESET,       
                        
            PULSE_VECTOR => PULSE_VECTOR,
                         
            COUNTS_A     => COUNTS_A,   
            COUNTS_B     => COUNTS_B,   
            COUNTS_C     => COUNTS_C,   
            COUNTS_D     => COUNTS_D,   
            COUNTS_AB    => COUNTS_AB,  
            COUNTS_AC    => COUNTS_AC,  
            COUNTS_AD    => COUNTS_AD,  
            COUNTS_BC    => COUNTS_BC,  
            COUNTS_BD    => COUNTS_BD,  
            COUNTS_CD    => COUNTS_CD,  
            COUNTS_ABC   => COUNTS_ABC, 
            COUNTS_ABD   => COUNTS_ABD, 
            COUNTS_ACD   => COUNTS_ACD, 
            COUNTS_BCD   => COUNTS_BCD, 
            COUNTS_ABCD  => COUNTS_ABCD
        );

end Behavioral;

